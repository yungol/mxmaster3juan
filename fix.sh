#!/bin/bash
sudo bash -c "
cp /home/juan/codigo/proyectos/mxmaster3juan/config/systemd/mxmaster3-bt-connect.sh /usr/local/bin/mxmaster3-bt-connect.sh
chmod +x /usr/local/bin/mxmaster3-bt-connect.sh
sed -i 's/^#ReconnectAttempts=7/ReconnectAttempts=7/' /etc/bluetooth/main.conf
sed -i 's/^#ReconnectIntervals=1,2,4,8,16,32,64/ReconnectIntervals=1,2,4,8,16,32,64/' /etc/bluetooth/main.conf
systemctl restart bluetooth
echo 'Listo.'
"
