#Variables
IPTABLES=/sbin/iptables
EXTIF="enp0s3"
INTIF="enp0s8"
DMZIF="enp0s9"

#IPBASTION="192.168.1.200"
#IPLAMPIAO="10.10.10.151"
#IPCLIENTE="10.10.10.150"
#REDINTERNA="10.10.10.0/24"

#-----------------------------------------------------------------------------------------

# REGLAS POR DEFECTO
$IPTABLES -P INPUT ACCEPT
$IPTABLES -F INPUT
$IPTABLES -P OUTPUT ACCEPT
$IPTABLES -F OUTPUT
$IPTABLES -P FORWARD ACCEPT
$IPTABLES -F FORWARD
$IPTABLES -t nat -F
echo "Reglas limpiadas"

#-----------------------------------------------------------------------------------------

# REGLA DE CONEXION A INTERNET
$IPTABLES -t nat -A POSTROUTING -s 73.210.200.0/24 -o enp0s3 -j MASQUERADE
echo "Conexion a internet dentro de la red interna"

#-----------------------------------------------------------------------------------------

# REGLAS DE DIRECCIONAMIENTO Y PUERTOS ABIERTOS
$IPTABLES -A FORWARD -i enp0s3 -p tcp --dport 23 -j ACCEPT
$IPTABLES -A PREROUTING -t nat -p tcp --dport 23 -j DNAT --to 10.10.10.150:22

$IPTABLES -A FORWARD -i enp0s3 -p tcp --dport 24 -j ACCEPT

$IPTABLES -A FORWARD -i enp0s3 -p tcp --dport 10000 -j ACCEPT
$IPTABLES -A PREROUTING -t nat -p tcp --dport 10000 -j DNAT --to 192.168.1.200:10000

$IPTABLES -A FORWARD -i enp0s3 -p tcp --dport 22 -j ACCEPT
#$IPTABLES -A PREROUTING -t nat -p tcp --dport 22 -j DNAT --to 73.210.200.150:22

$IPTABLES -A FORWARD -i enp0s3 -p tcp --dport 80 -j ACCEPT
$IPTABLES -A PREROUTING -t nat -p tcp --dport 80 -j DNAT --to 73.210.200.150:80

$IPTABLES -A FORWARD -i enp0s3 -p tcp --dport 1898 -j ACCEPT
$IPTABLES -A PREROUTING -t nat -p tcp --dport 1898 -j DNAT --to 73.210.200.150:1898
echo "Puertos abiertos y redireccion activados"

#----------------------------------------------------------------------------------------

# REGLAS DE LOGS/BITACORAS

$IPTABLES -A INPUT -p icmp -j LOG --log-prefix "Trafico PING "
$IPTABLES -A INPUT -p tcp --dport 22 -j LOG --log-prefix "Trafico SSH "
$IPTABLES -A INPUT -p tcp --dport 80 -j LOG --log-prefix "Trafico WEB "
$IPTABLES -A INPUT -p tcp --dport 1898 -j  LOG --log-prefix "Trafico DRUPAL "
echo "Reglas de bitacora activadas"

#----------------------------------------------------------------------------------------

# REGLAS NO ACTIVAS

#----------------------------------------------------------------------------------------

# Regla de redireccion de WEBMIN de cliente
#$IPTABLES -A FORWARD -i enp0s3 -p tcp --dport 10000 -j ACCEPT
#$IPTABLES -A PREROUTING -t nat -p tcp --dport 10000 -j DNAT --to 10.10.50.200:10000

#----------------------------------------------------------------------------------------

# Bloqueo externo

#$IPTABLES -A INPUT -i enp0s3 -p ICMP -j DROP

#---------------------------------------------------------------------------------------

# Bloqueo de la red interna

#$IPTABLES -A INPUT -i enp0s8 -s 10.10.10.0/24 -p ICMP -j DROP
#echo "Reglas de bloqueo aplicadas"
