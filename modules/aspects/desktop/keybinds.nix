{ den, ... }:
let
  meh = "SUPER + SHIFT + CTRL";
in
{
  _module.args.meh = meh;

  den.quirks.app-binds.description = "Application launch keybinds contributed by aspects";

  den.policies.app-binds-to-host =
    { user, ... }:
    let
      inherit (den.lib.policy) pipe;
    in
    [ (pipe.from "app-binds" [ pipe.expose ]) ];

  den.schema.user.includes = [ den.policies.app-binds-to-host ];

  den.aspects.desktop.keybinds.homeManager =
    { app-binds, pkgs, ... }:
    let
      inherit (pkgs) lib;

      isLinux = pkgs.stdenv.hostPlatform.isLinux;

      hypr-app-open = pkgs.hypr-app-open;

      appBinds = lib.mergeAttrsList (map (entry: entry.linux or { }) app-binds);
      lua = lib.generators.mkLuaInline;

      exec = command: lua ''hl.dsp.exec_cmd("${command}")'';
      dms = command: exec "dms ${command}";
      openApp =
        { client, launcher }:
        exec "${hypr-app-open}/bin/hypr-app-open ${client} ${launcher}";
      focus = direction: lua ''hl.dsp.focus({ direction = "${direction}" })'';
      move = direction: lua ''hl.dsp.window.move({ direction = "${direction}" })'';
      focusMonitor = monitor: lua ''hl.dsp.focus({ monitor = "${monitor}" })'';
      moveMonitor = monitor: lua ''hl.dsp.window.move({ monitor = "${monitor}" })'';
      focusWorkspace = workspace: lua ''hl.dsp.focus({ workspace = "${workspace}" })'';
      moveWorkspace = workspace: lua ''hl.dsp.window.move({ workspace = "${workspace}" })'';

      directions = {
        h = "l";
        j = "d";
        k = "u";
        l = "r";
      };

      directional =
        prefix: action:
        lib.mapAttrs' (key: direction: lib.nameValuePair "${prefix}${key}" (action direction)) directions;

      withOptions = options: action: { inherit action options; };

      mouse = withOptions { mouse = true; };
      locked = withOptions { locked = true; };
      repeating = withOptions {
        locked = true;
        repeating = true;
      };

      workspaceBindings = builtins.listToAttrs (
        lib.concatMap (
          i:
          let
            workspace = toString i;
          in
          [
            (lib.nameValuePair "SUPER + ${workspace}" (focusWorkspace workspace))
            (lib.nameValuePair "SUPER + SHIFT + ${workspace}" (moveWorkspace workspace))
          ]
        ) (lib.range 1 9)
      );

      bindings =
        lib.mapAttrs (_: openApp) appBinds
        // {
          "SUPER + Q" = lua "hl.dsp.window.close()";
          "SUPER + F" = lua "hl.dsp.window.fullscreen()";
          "SUPER + SHIFT + F" = lua ''hl.dsp.window.float({ action = "toggle" })'';
          "SUPER + SHIFT + P" = lua "hl.dsp.window.pin()";
        }
        // directional "SUPER + " focus
        // directional "SUPER + SHIFT + " move
        // directional "CTRL + SUPER + " focusMonitor
        // directional "CTRL + SUPER + SHIFT + " moveMonitor
        // {
          "PRINT" = dms "screenshot";
          "SUPER + PRINT" = dms "screenshot full";
          "SUPER + C" = dms "color pick -a";
          "SUPER + Space" = dms "ipc call spotlight toggle";
          "SUPER + V" = dms "ipc call clipboard toggle";
          "SUPER + N" = dms "ipc call notifications toggle";
          "SUPER + ALT + L" = dms "ipc call lock lock";
          "SUPER + SHIFT + N" = dms "ipc call night toggle";

          "XF86AudioMute" = locked (dms "ipc call audio mute");
          "XF86AudioMicMute" = locked (dms "ipc call audio micmute");
          "XF86AudioNext" = locked (dms "ipc call mpris next");
          "XF86AudioPrev" = locked (dms "ipc call mpris previous");
          "XF86AudioPlay" = locked (dms "ipc call mpris playPause");
          "XF86AudioStop" = locked (dms "ipc call mpris stop");

          "XF86AudioRaiseVolume" = repeating (dms "ipc call audio increment 3");
          "XF86AudioLowerVolume" = repeating (dms "ipc call audio decrement 3");
          "XF86MonBrightnessUp" = repeating (dms "ipc call brightness increment 5");
          "XF86MonBrightnessDown" = repeating (dms "ipc call brightness decrement 5");

          "SUPER + mouse:272" = mouse (lua "hl.dsp.window.drag()");
          "SUPER + mouse:273" = mouse (lua "hl.dsp.window.resize()");
        }
        // workspaceBindings;

      toBind =
        key: value:
        if lib.isAttrs value && value ? action then
          {
            _args = [
              key
              value.action
              value.options
            ];
          }
        else
          {
            _args = [
              key
              value
            ];
          };
    in
    {
      wayland.windowManager.hyprland.settings = lib.mkIf isLinux {
        config = {
          input = {
            kb_layout = "us";

            repeat_rate = 50; # hz
            repeat_delay = 200; # ms

            # Mouse focus will not switch to the hovered window unless the mouse crosses a window boundary
            follow_mouse = 1;
            mouse_refocus = false;
          };
        };

        bind = lib.mapAttrsToList toBind bindings;
      };
    };

  den.aspects.desktop.keybinds.darwin =
    {
      host,
      app-binds,
      lib,
      ...
    }:
    let
      userName = builtins.head (builtins.attrNames host.users);

      darwinBinds = lib.mergeAttrsList (map (bind: bind.darwin or { }) app-binds);

      openApp =
        {
          app,
          homeManager ? false,
        }:
        let
          applications =
            if homeManager then "/Users/${userName}/Applications/Home Manager Apps" else "/Applications";
        in
        ''exec-and-forget open -a "${applications}/${app}.app"'';
    in
    {
      services.aerospace.settings.mode.main.binding = {
        ctrl-alt-h = "focus --boundaries all-monitors-outer-frame --boundaries-action wrap-around-all-monitors left";
        ctrl-alt-j = "focus --boundaries all-monitors-outer-frame --boundaries-action wrap-around-all-monitors down";
        ctrl-alt-k = "focus --boundaries all-monitors-outer-frame --boundaries-action wrap-around-all-monitors up";
        ctrl-alt-l = "focus --boundaries all-monitors-outer-frame --boundaries-action wrap-around-all-monitors right";

        ctrl-alt-shift-h = "move left";
        ctrl-alt-shift-j = "move down";
        ctrl-alt-shift-k = "move up";
        ctrl-alt-shift-l = "move right";

        alt-minus = "resize smart -50";
        alt-equal = "resize smart +50";

        cmd-backtick = "exec-and-forget screencapture -ic";
      }
      // lib.mapAttrs (_: openApp) darwinBinds
      // (builtins.foldl' (acc: elem: acc // elem) { } (
        builtins.genList (
          i:
          let
            ws = toString (i + 1);
          in
          {
            "ctrl-alt-${ws}" = "workspace ${ws}";
            "ctrl-alt-shift-${ws}" = "move-node-to-workspace ${ws} --focus-follows-window";
          }
        ) 9
      ));

      system.keyboard.enableKeyMapping = true;
    };
}
