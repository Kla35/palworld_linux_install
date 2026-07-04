export USERNAME={{ .install.username }}
export PASSWORD={{ .install.password }}
export INSTALL_DIR=/home/{{ .install.username }}
export ADMIN_PASSWORD={{ .server.config.admin_password }}
export SERVER_NAME={{ .server.config.server_name }}
export SERVER_PASSWORD={{ .server.config.server_password }}
export PAL_EGG={{ .server.config.pal_egg }}