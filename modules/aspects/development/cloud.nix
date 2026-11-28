{
  den.aspects.development.cloud.homeManager =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        awscli2
        ssm-session-manager-plugin
        hf
      ];

      xdg.configFile."fish/completions/aws.fish".text = ''
        function __fish_aws_completer
            set -lx COMP_LINE (commandline -cp)
            set -lx COMP_POINT (string length -- (commandline -cp))
            ${pkgs.awscli2}/bin/aws_completer
        end
        complete -c aws -f -a '(__fish_aws_completer)'
      '';
    };
}
