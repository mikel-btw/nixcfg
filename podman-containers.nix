{ config, pkgs, ... }:

let
  user = "mikel";
  net = "podman-parqueadero-net.service";
in
{
  virtualisation.oci-containers.backend = "podman";

  
  users.users.${user}.linger = true;

  
  systemd.services.podman-parqueadero-net = {
    description = "Crear red podman parqueadero-net (rootless)";
    before = [
      "podman-parqueadero-db.service"
      "podman-parqueadero-php.service"
      "podman-parqueadero-pma.service"
    ];
    wants = [ "linger-users.service" ];
    after = [ "linger-users.service" ];
    environment.HOME = config.users.users.${user}.home;
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      User = user;
    };
    script = ''
      ${pkgs.podman}/bin/podman network exists parqueadero-net || \
      ${pkgs.podman}/bin/podman network create parqueadero-net
    '';
  };

  
  systemd.services.podman-parqueadero-db  = { requires = [ net ]; after = [ net ]; };
  systemd.services.podman-parqueadero-php = { requires = [ net ]; after = [ net ]; };
  systemd.services.podman-parqueadero-pma = { requires = [ net ]; after = [ net ]; };

  virtualisation.oci-containers.containers = {

    parqueadero-db = {
      image = "mariadb:11";
      autoStart = false;
      podman.user = user;
      networks = [ "parqueadero-net" ];
      environment = {
        MYSQL_ROOT_PASSWORD = "root";
        MYSQL_DATABASE      = "trabajo30";
        MYSQL_USER          = "parqueadero";
        MYSQL_PASSWORD      = "parqueadero123";
      };
      
      volumes = [ "/home/mikel/Documentos/ParqueaderoMySQL:/var/lib/mysql:U" ];
      ports   = [ "3306:3306" ];
    };

    parqueadero-php = {
      image     = "php:8.2-apache";
      autoStart = false;
      podman.user = user;
      networks  = [ "parqueadero-net" ];
      volumes   = [ "/home/mikel/Documentos/ParqueaderoPHP:/var/www/html" ];
      ports     = [ "8080:80" ];
      dependsOn = [ "parqueadero-db" ];
    };

    parqueadero-pma = {
      image    = "phpmyadmin:latest";
      autoStart = false;
      podman.user = user;
      networks = [ "parqueadero-net" ];
      environment = {
        PMA_HOST     = "parqueadero-db";
        PMA_USER     = "parqueadero";
        PMA_PASSWORD = "parqueadero123";
      };
      ports     = [ "8081:80" ];
      dependsOn = [ "parqueadero-db" ];
    };
  };
}
