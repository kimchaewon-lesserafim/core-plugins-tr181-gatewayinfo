{%
    // find out how many wan interfaces we have
    let wan_interfaces=0;
    for (let Itf in BD.Interfaces) {
        if (Itf.Upstream == "true" || Itf.DefaultUpstream == "true") {
            wan_interfaces++;
        }
    }
%}    

#include "mod_sahtrace.odl";

%config {
    // Application name
    name = "tr181-gatewayinfo";

    sahtrace = {
        type = "syslog"
    };

    trace-zones = {
        gatewayinfo = 500
    };
    
    backend-dir = [ "/usr/bin/mods/usp", "/usr/bin/mods/amxb" ];
    usp = {
        translate = {
            "'GatewayInfo.'" = "Device.GatewayInfo."
        },
        registrations = [
            "Device.GatewayInfo."
        ]
    };

    ubus = {
        register-on-start-event = true
    };

    proxy-object = {
        "'Device.GatewayInfo.'" = "CWMPGatewayInfo."
    };

    definition_file = "${name}_definition.odl";

    NetModelIntfName = "{% (wan_interfaces == 0) ? print("ip-lan") : print("ip-wan") %}";
}

include "${definition_file}";

import "${name}.so" as "${name}";

%define {
    entry-point tr181-gatewayinfo.gatewayinfo_main;
}
