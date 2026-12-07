install_user() {
# Install missing directories
mkdir -p /mnt/home/$_USER_NAME/{Public,Templates,Desktop,Projects}

# we cant use the standard way, we have zfs dataset mountet in home with english names
cat > "/mnt/home/$_USER_NAME/.config/user-dirs.dirs" << 'EOF'
# Edit this file to rename the system's default directories. 
#
XDG_DESKTOP_DIR="$HOME/Desktop"
XDG_DOWNLOAD_DIR="$HOME/Downloads"
XDG_TEMPLATES_DIR="$HOME/Templates"
XDG_PUBLICSHARE_DIR="$HOME/Public"
XDG_DOCUMENTS_DIR="$HOME/Documents"
XDG_MUSIC_DIR="$HOME/Music"
XDG_PICTURES_DIR="$HOME/Pictures"
XDG_VIDEOS_DIR="$HOME/Videos"
XDG_PROJECTS_DIR="$HOME/Projects"
EOF

# Create user
arch-chroot /mnt useradd -U -G wheel,audio,video,storage,render,optical,input,games -d "/home/$_USER_NAME" "$_USER_NAME"
arch-chroot /mnt chpasswd <<< "$_USER_NAME:$_USER_PASSWD"
arch-chroot /mnt chpasswd <<< "root:$_USER_PASSWD"

# add user to the sudo group
echo "$_USER_NAME ALL=(ALL:ALL) ALL" >> /mnt/etc/sudoers

# set permissions on home directory
chown -R "$_USER_NAME:$_USER_NAME" "/mnt/home/$_USER_NAME"
chmod 750 "/mnt/home/$_USER_NAME"
}
