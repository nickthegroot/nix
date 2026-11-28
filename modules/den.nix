{ lib, inputs, ... }:
let
  me = {
    fullName = "Nick DeGroot";
    mail = "nick@nickthegroot.com";
    workMail = "nick.degroot@digs.com";
  };
in
{
  imports = [ inputs.den.flakeModule ];

  den.hosts.x86_64-linux.okabe-rintarou.users.nickthegroot = me;
  den.hosts.x86_64-linux.urushibara-luka.users.nickthegroot = me;
  den.hosts.aarch64-darwin.kurisu-makise.users.nickthegroot = me;
  den.hosts.aarch64-darwin.hiyajou-maho.users.nickthegroot = me;

  den.schema.user.classes = lib.mkDefault [ "homeManager" ];

  den.migrations.user-host-content.acknowledged = true;
}
