[Unit]
Description=Palworld Server service
After=network-online.target
 
[Service]
Type=simple
User={{ .install.username }}
Group={{ .install.username }}
 
ExecStart=/home/{{ .install.username }}/Steam/steamapps/common/PalServer/PalServer.sh -publiclobby
 
Restart=on-failure
 
[Install]
WantedBy=multi-user.target