+++
title = 'Widgets/default_theme.jai'
+++

## Index
Structs:

| Name | Brief Description |
| - | - |
| [DefaultTheme](/files/file_Widgets_default_theme_jai#defaulttheme_135829218498176) | Struct containing all styles for the default widgets. |

Functions:

| Name | Brief Description |
| - | - |
| [GetDefaultThemes](/files/file_Widgets_default_theme_jai#getdefaultthemes_135829219171088) | Retrieve the default light and dark themes. |
| [SetGlobalTextSize](/files/file_Widgets_default_theme_jai#setglobaltextsize_135829219170672) | Set a Theme's global text size. |
| [SetupDefaultTheme](/files/file_Widgets_default_theme_jai#setupdefaulttheme_135829219170880) | Easy setup of the DefaultTheme. |


## Structs
### DefaultTheme {#defaulttheme_135829218498176}
Struct containing all styles for the default widgets.

Members:
| Name | Type | Description |
| - | -: | - |
| theme | Theme |  |
| base | BoxStyle |  |
| accent | BoxStyle |  |
| text | TextStyle |  |
| label_and_content | LabelAndContentStyle |  |
| clickable_text | StateStyle(T=ClickableTextStateStyle) |  |
| button | StateStyle(T=ButtonStateStyle) |  |
| button_small | StateStyle(T=ButtonStateStyle) |  |
| button_accent | StateStyle(T=ButtonStateStyle) |  |
| button_positive | StateStyle(T=ButtonStateStyle) |  |
| button_negative | StateStyle(T=ButtonStateStyle) |  |
| toggle | StateStyle(T=ButtonStateStyle) |  |
| slider | SliderStyle |  |
| fill_slider | SliderStyle |  |
| knob_slider | SliderStyle |  |
| scrollbar | ScrollbarStyle |  |
| text_input | TextInputStyle |  |
| checkbox | StateStyle(T=CheckboxStateStyle) |  |
| radio_button | StateStyle(T=RadioButtonStateStyle) |  |
| menu_bar | BoxStyle |  |
| menu_item | MenuItemStyle |  |
| menu | MenuStyle |  |
| separator | SeparatorStyle |  |
| subwindow | SubwindowStyle |  |
| color_picker | ColorPickerStyle |  |
| color_input | ColorInputStyle |  |
| color_preview | ColorPreviewStyle |  |
| combo | ComboStyle |  |
| tooltip | TooltipStyle |  |
| table | TableStyle |  |
| progress_bar | ProgressBarStyle |  |
| tree_node | TreeNodeStyle |  |
| collapsing_header | TreeNodeStyle |  |
| tab_bar | BoxStyle |  |
| tab | TabStyle |  |
| dock_space | DockSpaceStyle |  |
| container | ContainerStyle |  |
| debug_view | DebugViewStyle |  |
| grid_view | GridViewStyle |  |

## Functions
### GetDefaultThemes {#getdefaultthemes_135829219171088}
```jai
GetDefaultThemes :: inline () -> light: *Theme, dark: *Theme
```

Retrieve the default light and dark themes.

### SetGlobalTextSize {#setglobaltextsize_135829219170672}
```jai
SetGlobalTextSize :: (theme: *Theme, new_size: u8)
```

Set a Theme's global text size. Iterate over all the styles and scale all text_size fields in TextStyles accordingly. The function fetches the "text" TextStyle as a base for how much scaling needs to be applied.

### SetupDefaultTheme {#setupdefaulttheme_135829219170880}
```jai
SetupDefaultTheme :: (theme: *DefaultTheme, base_text_size: u8, base_background_color: RGBA8, base_accent_color: RGBA8, rounding_factor := 1.0)
```

Setup a DefaultTheme using a text size, a base color for the background and a base color for accentuation.

