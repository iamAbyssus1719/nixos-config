
{ inputs, ... }:
{
  imports = [
    inputs.luciole.homeModules.default
  ];

  programs.luciole.enable = true;

  xdg.configFile = {
    "luciole/config.toml".text = ''
      schema_version = 1

      [browser]
      color_scheme = "dark"
      view_mode = "grid"
      density = "comfortable"
      grid_icon_size = 96
      show_hidden = false
      show_preview = true
      preview_width = 320
      directories_first = true
      sort_by = "name"
      time_format = "24h"
      background_opacity = 1.0
      corner_radius_scale = 1.0
    '';

    "luciole/colors.toml".text = ''
      [dark]
      primary = "#87B158"
      on_primary = "#282828"
      primary_container = "#3C4841"
      on_primary_container = "#87B158"

      secondary = "#83A598"
      on_secondary = "#282828"
      secondary_container = "#3C4841"
      on_secondary_container = "#83A598"

      tertiary = "#D3869B"
      on_tertiary = "#282828"
      tertiary_container = "#54303E"
      on_tertiary_container = "#D3869B"

      error = "#FB4934"
      on_error = "#282828"
      error_container = "#642B25"
      on_error_container = "#FB4934"

      surface = "#282828"
      surface_container_low = "#1D2021"
      surface_container = "#262626"
      surface_container_high = "#32302F"
      surface_container_highest = "#3C3836"

      on_surface = "#EBDBB2"
      on_surface_variant = "#D5C4A1"
      outline_variant = "#665C54"

      hover = "#87B158"
      on_hover = "#282828"

      shadow = "#1D2021"
      scrim = "#1D2021"
    '';
  };
}
