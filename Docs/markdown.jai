AppendMarkdownRef :: (builder: *String_Builder, doc: *DocElement) {
    AppendMarkdownPath :: (builder: *String_Builder, doc: *DocElement) {
        root := doc;
        while root.parent {
            root = root.parent;
        }

        print_to_builder(builder, "/docs/files/file_%#%_%", root.name, to_lower_copy(doc.name), cast(u64, doc));
    }

    print_to_builder(builder, "[%](", doc.name);
    AppendMarkdownPath(builder, doc);
    print_to_builder(builder, ")");
}

AppendMarkdownFileHeader :: (builder: *String_Builder, file: *DocFile) {
    AppendMarkdownIndex :: (builder: *String_Builder, file: *DocFile, name: string, docs: []*$T) {
        if docs.count <= 0 {
            return;
        }

        print_to_builder(builder, "%:\n\n", name);
        print_to_builder(builder, "| Name | Brief Description |\n");
        print_to_builder(builder, "| - | - |\n");

        for docs {
            print_to_builder(builder, "| ");
            AppendMarkdownRef(builder, it);
            print_to_builder(builder, " | % |\n", it.brief);
        }

        print_to_builder(builder, "\n");
    }

    print_to_builder(builder, "+++\n");
    print_to_builder(builder, "title = '%'\n", file.short_filename);
    print_to_builder(builder, "+++\n\n");

    print_to_builder(builder, "## Index\n");
    AppendMarkdownIndex(builder, file, "Structs", file.structs);
    AppendMarkdownIndex(builder, file, "Enums", file.enums);
    AppendMarkdownIndex(builder, file, "Functions", file.functions);

    print_to_builder(builder, "\n");
}

AppendMarkdownDocStructMembers :: (builder: *String_Builder, doc: *DocStruct) {
    print_to_builder(builder, "| Name | Type | Description |\n");
    print_to_builder(builder, "| - | -: | - |\n");

    has_anon_types := false;
    for doc.members {
        desc := ifx it.description then it.description else it.brief;
        print_to_builder(builder, "| % | % | % |\n", it.name, cast(*Type, *it.type).*, desc);

        if it.anonymous_type_documentation {
            has_anon_types = true;
        }
    }

    if has_anon_types || doc.sub_structs || doc.sub_enums || doc.sub_functions {
        print_to_builder(builder, "\n**Subtypes:**\n\n");
        for doc.members {
            if !it.anonymous_type_documentation {
                continue;
            }

            anon_type := it.anonymous_type_documentation;
            if anon_type.kind == {
            case .Struct;
                print_to_builder(builder, "Member ***%*** (struct):\n", it.name);
                AppendMarkdownDocStructMembers(builder, xx anon_type);
            case .Enum;
                print_to_builder(builder, "Member ***%*** (enum):\n", it.name);
                AppendMarkdownDocEnumValues(builder, xx anon_type);
            }
        }

        for doc.sub_structs {
            print_to_builder(builder, "Struct ***%***:\n", it.name);
            AppendMarkdownDocStructMembers(builder, it);
        }

        for doc.sub_enums {
            print_to_builder(builder, "Enum ***%***:\n", it.name);
            AppendMarkdownDocEnumValues(builder, it);
        }
    }

    print_to_builder(builder, "\n");
}

AppendMarkdownAnchor :: (builder: *String_Builder, doc: *DocElement) {
    print_to_builder(builder, "{#%_%}", to_lower_copy(doc.full_name), cast(u64, doc));
}

AppendMarkdownDocStruct :: (builder: *String_Builder, doc: *DocStruct) {
    print_to_builder(builder, "### %1 ", doc.full_name);
    AppendMarkdownAnchor(builder, doc);
    print_to_builder(builder, "\n");

    if doc.description {
        print_to_builder(builder, "%\n", doc.description);
    } else if doc.brief {
        print_to_builder(builder, "%\n", doc.brief);
    }

    print_to_builder(builder, "\n");

    print_to_builder(builder, "Members:\n");
    AppendMarkdownDocStructMembers(builder, doc);
}

AppendMarkdownDocEnumValues :: (builder: *String_Builder, doc: *DocEnum) {
    print_to_builder(builder, "| Name | Description |\n");
    print_to_builder(builder, "| - | - |\n");

    for doc.values {
        desc := ifx it.description then it.description else it.brief;
        print_to_builder(builder, "| % | % |\n", it.name, desc);
    }

    print_to_builder(builder, "\n");
}

AppendMarkdownDocEnum :: (builder: *String_Builder, doc: *DocEnum) {
    print_to_builder(builder, "### %1 ", doc.full_name);
    AppendMarkdownAnchor(builder, doc);
    print_to_builder(builder, "\n");

    if doc.description {
        print_to_builder(builder, "%\n", doc.description);
    } else if doc.brief {
        print_to_builder(builder, "%\n", doc.brief);
    }

    print_to_builder(builder, "\n");

    print_to_builder(builder, "Values:\n");
    AppendMarkdownDocEnumValues(builder, doc);
}

AppendMarkdownDocFunction :: (builder: *String_Builder, doc: *DocFunction) {
    print_to_builder(builder, "### %1 ", doc.full_name);
    AppendMarkdownAnchor(builder, doc);
    print_to_builder(builder, "\n");

    text := GetNodeText(doc.node);
    print_to_builder(builder, "```jai\n%\n```\n\n", text);

    if doc.description {
        print_to_builder(builder, "%\n\n", doc.description);
    } else if doc.brief {
        print_to_builder(builder, "%\n\n", doc.brief);
    }

    if doc.returns {
        print_to_builder(builder, "**Returns:** %\n\n", doc.returns);
    }

    if doc.see_also.count > 0 {
        print_to_builder(builder, "See also:\n");
        for doc.see_also {
            print_to_builder(builder, "* %\n", it);
        }

        print_to_builder(builder, "\n");
    }
}
