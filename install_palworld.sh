#!/bin/bash
# This script is gonna install a Palworld server

# Reset install
#sudo rm -rf $INSTALL_DIR/Steam
#sudo userdel -r steam

# Install script dependencies
# --- Install gomplate rep
curl -sSL https://raw.githubusercontent.com/upciti/wakemeops/main/assets/install_repository | sudo bash
# --- Install deps
sudo apt update
for var in openssl lib32gcc-s1 gomplate; do
    if ! dpkg -s $var &>/dev/null; then
        sudo apt install -y $var
    else
        echo "$var already installed"
    fi
    if [ $? -ne 0 ]; then
        echo "ERROR: Error while installing $var"
        exit -1
    fi
done

# [ENV] - Create and load env file
echo "[INSTALL][ENV] - Create and load env file"
gomplate -f templates/.env.tpl -c .=config.yaml -o .env
source .env

# [STEAMCMD] - Create Steam user
if ! id "$USERNAME" >/dev/null 2>&1; then
    sudo useradd -m -p $(openssl passwd -6 "$PASSWORD") steam
    echo "[INSTALL][STEAMCMD] - Username $USERNAME created"
else
    echo "[INSTALL][STEAMCMD] - Username $USERNAME already exists"
fi

# [STEAMCMD] - Create Steam folder
if [ -d "$INSTALL_DIR" ]; then
    sudo mkdir $INSTALL_DIR/Steam
    sudo chown steam:steam $INSTALL_DIR/Steam
    sudo chmod 764 $INSTALL_DIR/Steam
    echo "[INSTALL][STEAMCMD] - Steam folder created"
else
    echo "[INSTALL][STEAMCMD] - Steam folder already exists"
fi

# [STEAMCMD] - Install 
if [! -d "$INSTALL_DIR" ]; then
    echo "[INSTALL][STEAMCMD] - Install SteamCMD tool"
    sudo runuser -l $USERNAME -c 'cd ~/Steam && curl -sqL "https://steamcdn-a.akamaihd.net/client/installer/steamcmd_linux.tar.gz" | tar zxvf -'
    if [ $? -eq 0 ]; then
        echo "[INSTALL][STEAMCMD] - SteamCMD successfully installed"
    else
        echo "[INSTALL][STEAMCMD] - ERROR : SteamCMD not installed"
        exit 1
    fi
else
    echo "[INSTALL][STEAMCMD] -  SteamCMD already installed"
fi

# [STEAMCMD] - Update
echo "[INSTALL][STEAMCMD] - Update SteamCMD tool"
sudo runuser -l $USERNAME -c 'cd ~/Steam && ./steamcmd.sh +quit'
if [ $? -eq 0 ]; then
    echo "[INSTALL][STEAMCMD] - SteamCMD successfully updated"
else
    echo "[INSTALL][STEAMCMD] - ERROR : SteamCMD not updated"
    exit 2
fi

# [PALWORLD] - Install app
echo "[INSTALL][PALWORLD] - Install Palworld server"
sudo -u $USERNAME bash -lc '~/Steam/steamcmd.sh +login anonymous +app_update 2394010 validate +quit'
if [ $? -eq 0 ]; then
    echo "[INSTALL][STEAMCMD] - Palworld server successfully installed"
else
    echo "[INSTALL][STEAMCMD] - ERROR : Palworld server not installed"
    exit 3
fi

# [PALWORLD] - Configure app
echo "[INSTALL][PALWORLD] - Configure Palworld server"
CONFIG_FOLDER=/home/$USERNAME/Steam/steamapps/common/PalServer
cp $CONFIG_FOLDER/DefaultPalWorldSettings.ini $CONFIG_FOLDER/Pal/Saved/Config/LinuxServer/PalWorldSettings.ini
chown steam:steam $CONFIG_FOLDER/Pal/Saved/Config/LinuxServer/PalWorldSettings.ini
sed -Ei "s/(AdminPassword=)[^,)]*/\1\"${ADMIN_PASSWORD}\"/" $CONFIG_FOLDER/Pal/Saved/Config/LinuxServer/PalWorldSettings.ini # Config
sed -Ei "s/(ServerName=)[^,)]*/\1\"${SERVER_NAME}\"/" $CONFIG_FOLDER/Pal/Saved/Config/LinuxServer/PalWorldSettings.ini # Config
sed -Ei "s/(ServerPassword=)[^,)]*/\1\"${SERVER_PASSWORD}\"/" $CONFIG_FOLDER/Pal/Saved/Config/LinuxServer/PalWorldSettings.ini # Config
sed -Ei "s/(PalEggDefaultHatchingTime=)[^,)]*/\1\"${PAL_EGG}\"/" $CONFIG_FOLDER/Pal/Saved/Config/LinuxServer/PalWorldSettings.ini # Config

# [PALWORLD] - Create systemd file & reload daemon & launch it
echo "[INSTALL][PALWORLD] - Create Palworld systemd service"
gomplate -f templates/palworld.service.tpl -c .=config.yaml -o palworld.service
sudo mv palworld.service /usr/lib/systemd/system/palworld.service
echo "[INSTALL][PALWORLD] - Palworld systemd service created"
echo "[INSTALL][PALWORLD] - Starting Palworld server..."
sudo systemctl daemon-reload
sudo systemctl enable palworld 
sudo systemctl start palworld 
echo "[INSTALL][PALWORLD] - Palworld server ready"
