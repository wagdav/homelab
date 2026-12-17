{ config, ... }:
let

  prometheus_client_port = 9883;
  mqtt_port = 1883;

in
{
  imports = [ ./consul-catalog.nix ];

  services.zigbee2mqtt = {
    enable = true;
    settings = {
      mqtt.server = "mqtt://nats:1883";
      serial = {
        port = "/dev/serial/by-id/usb-Itead_Sonoff_Zigbee_3.0_USB_Dongle_Plus_V2_40bc51d30591f011bbdd7b6236f0e4ad-if00-port0";
        adapter = "ember";
      };
    };
  };

  services.mosquitto = {
    enable = true;
    listeners = [
      {
        acl = [ "pattern readwrite #" ];
        omitPasswordAuth = true;
        settings.allow_anonymous = true;
      }
    ];
  };

  services.telegraf = {
    enable = true;

    extraConfig = {
      inputs.mqtt_consumer = [
        {
          servers = [ "tcp://127.0.0.1:${toString mqtt_port}" ];
          topics = [ "tele/+/SENSOR" "tele/+/STATE" ];
          data_format = "json";
          json_string_fields = [ "POWER" ];
          topic_parsing = [
            {
              topic = "tele/+/+";
              fields = "_/device/_";
            }
          ];
        }
        {
          servers = [ "tcp://nats:1883" ];
          topics = [ "zigbee2mqtt/+" ];
          data_format = "json";
          topic_parsing = [
            {
              topic = "zigbee2mqtt/+";
              fields = "_/device";
            }
          ];
        }
      ];

      processors.enum = [
        { }
        {
          mapping = [
            {
              fields = [ "POWER" ];
              value_mappings = {
                ON = 1;
                OFF = 0;
              };
            }
          ];
        }
        {
          mapping = [
            {
              fields = [ "device" ];
              dest = "room";
              value_mappings = {
                "tasmota_082320" = "Living room";
                "tasmota_0E63DE" = "Bedroom";
                "tasmota_96804E" = "Living room";
                "tasmota_D892EA" = "Study";
                "tasmota_D8A2DD" = "Kitchen";
                "0xcc36bbfffe009e3b" = "Living room";
                "0xcc36bbfffe7f95d3" = "Kitchen";
                "0xcc36bbfffe7fa019" = "Study";
                "0xcc36bbfffe80655e" = "Bedroom";
              };
            }
          ];
        }
      ];

      outputs.prometheus_client = {
        listen = ":${toString prometheus_client_port}";
        metric_version = 2;
        export_timestamp = true;
        expiration_interval = "5m";
      };
    };
  };

  services.consul.catalog = [
    {
      name = "mosquitto";
      port = mqtt_port;
    }
    {
      name = "telegraf";
      port = prometheus_client_port;
    }
  ];

  networking.firewall.allowedTCPPorts = [
    mqtt_port
    prometheus_client_port
  ];
}
