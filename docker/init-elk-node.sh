sysctl -w vm.swappiness=1
echo 'vm.swappiness=1' >> /etc/sysctl.conf

sysctl -w vm.max_map_count=262144
echo 'vm.max_map_count=262144' >> /etc/sysctl.conf

mkdir -p /var/local/dcm4chee-arc/elasticsearch
mkdir -p /var/local/dcm4chee-arc/logstash
touch /var/local/dcm4chee-arc/logstash/filter-hashtree
chown 1000:1000 /var/local/dcm4chee-arc/logstash/filter-hashtree
