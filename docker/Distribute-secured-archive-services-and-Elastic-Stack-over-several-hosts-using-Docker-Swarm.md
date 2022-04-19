###### Secured archive services using [Keycloak](http://www.keycloak.org/) as Authentication Server and storing System and Audit Logs to [Elastic Stack](https://www.elastic.co/products) distributed over 3 nodes:

![](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/uml/distribute-archive-services.svg)

##### Ensure that there is a hostname entry in your DNS server for the Archive Node.

##### (Optional) Create system groups and users with particular group and user IDs used by the archive services

###### On the Archive Node
```
$ sudo -i
# groupadd -r dcm4chee-arc --gid=1023 && useradd -r -g dcm4chee-arc --uid=1023 dcm4chee-arc
# groupadd -r keycloak-dcm4chee --gid=1029 && useradd -r -g keycloak-dcm4chee --uid=1029 keycloak-dcm4chee
# exit
```
###### On the Database Node
```
$ sudo -i
# groupadd -r slapd-dcm4chee --gid=1021 && useradd -r -g slapd-dcm4chee --uid=1021 slapd-dcm4chee
# groupadd -r postgres-dcm4chee --gid=999 && useradd -r -g postgres-dcm4chee --uid=999 postgres-dcm4chee
# exit
```

##### [System Configuration for Elasticsearch](https://www.elastic.co/guide/en/elasticsearch/reference/current/system-config.html) on the Elastic Stack Node

- [Disable swapping](https://www.elastic.co/guide/en/elasticsearch/reference/current/setup-configuration-memory.html)

``` 
$ sudo -i
# sysctl -w vm.swappiness=1
# echo 'vm.swappiness=1' >> /etc/sysctl.conf (to persist reboots)
# exit
```

- [Ensure sufficient virtual memory for Elasticsearch](https://www.elastic.co/guide/en/elasticsearch/reference/current/vm-max-map-count.html)

``` 
$ sudo -i
# sysctl -w vm.max_map_count=262144
# echo 'vm.max_map_count=262144' >> /etc/sysctl.conf (to persist reboots)
# exit
```

##### Create host directories for bind mounts

###### On the Archive Node
```
$ sudo mkdir -p /var/local/dcm4chee-arc/keycloak
$ sudo mkdir -p /var/local/dcm4chee-arc/wildfly
$ sudo mkdir -p /var/local/dcm4chee-arc/storage
```

###### On the Database Node
```
$ sudo mkdir -p /var/local/dcm4chee-arc/ldap
$ sudo mkdir -p /var/local/dcm4chee-arc/slapd.d
$ sudo mkdir -p /var/local/dcm4chee-arc/db
```

###### On the Elastic Stack Node
```
$ sudo mkdir -p /var/local/dcm4chee-arc/elasticsearch
$ sudo mkdir -p /var/local/dcm4chee-arc/logstash
$ sudo touch /var/local/dcm4chee-arc/logstash/filter-hashtree
```
Ensure that Logstash (uid=1000) has write access to the mapped out file used to persist the fingerprint of the last audit
message - configurable by environment variable [HASH_FILE](https://github.com/dcm4che-dockerfiles/logstash-dcm4chee#hashtree_file):
```
$ sudo chown 1000:1000 /var/local/dcm4chee-arc/logstash/filter-hashtree
```

##### Create a swarm

Run the following command to create a new swarm on any of the nodes:
```
$ docker swarm init --advertise-addr <NODE-IP>
```
E.g.:
```console
$ docker swarm init --advertise-addr 192.168.99.100
Swarm initialized: current node (dxn1zf6l61qsb1josjja83ngz) is now a manager.

To add a worker to this swarm, run the following command:

    docker swarm join \
    --token SWMTKN-1-49nj1cmql0jkz5s954yi3oex3nedyz0fb0xx14ie39trti4wxv-8vxv8rssmk743ojnwacrr2e7c \
    192.168.99.100:2377

To add a manager to this swarm, run 'docker swarm join-token manager' and follow the instructions.
```

On each of the other 2 nodes run the command produced by the `$ docker swarm init` output to
create a worker node joined to the swarm, e.g.:
```
$ docker swarm join \
--token  SWMTKN-1-49nj1cmql0jkz5s954yi3oex3nedyz0fb0xx14ie39trti4wxv-8vxv8rssmk743ojnwacrr2e7c \
192.168.99.100:2377

This node joined a swarm as a worker.
```

To view a list of nodes in the swarm run `$ docker node ls` from the manager node
(= where you created the swarm), e.g.:
```console
$ docker node ls
ID                            HOSTNAME            STATUS              AVAILABILITY        MANAGER STATUS
jill34qzqqz9x5zlo5vg69sq4     elk-node            Ready               Active              
o5xraaz2lhxe8bhmjt22mzzka *   arc-node            Ready               Active              Leader
rw89dvm047372gswfmzp0v0vh     db-node             Ready               Active              
```

Continue using [Docker Service](#use-docker-service) or [Docker Stack](#use-docker-stack) alternatively:

### [Use Docker Service](https://docs.docker.com/engine/reference/commandline/service/)

1. ##### Create an overlay network

    Create an overlay network on the manager node:
    ```
    $ docker network create --driver overlay dcm4chee_default
    ```

2. ##### Deploy Elasticsearch to the swarm

    Create a Swarm Service running Elasticsearch on the Elastic Stack node, e.g:
    ```
    $ docker service create \
               --network dcm4chee_default \
               --name elasticsearch \
               --constraint 'node.hostname == <elk-node>' \
               -e ES_JAVA_OPTS="-Xms1024m -Xmx1024m" \
               -e TAKE_FILE_OWNERSHIP=1 \
               -e discovery.type=single-node \
               -p published=9200,target=9200,mode=host \
               -p published=9300,target=9300,mode=host \
               --endpoint-mode dnsrr \
               --mount type=bind,src=/etc/localtime,dst=/etc/localtime,readonly \
               --mount type=bind,src=/etc/timezone,dst=/etc/timezone,readonly \
               --mount type=bind,src=/var/local/dcm4chee-arc/elasticsearch,dst=/usr/share/elasticsearch/data \
               -d docker.elastic.co/elasticsearch/elasticsearch:7.17.0
    ```

    You have to replace `<elk-node>`  by the hostname of the Elastic Stack node.

    `-e ES_JAVA_OPTS="-Xms1024m -Xmx1024m"` - sets the [JVM heap size used by Elasticsearch](https://www.elastic.co/guide/en/elasticsearch/reference/master/heap-size.html).

    `-e TAKE_FILE_OWNERSHIP=1` - forces the container to [mutate the ownership of bind-mounts](https://www.elastic.co/guide/en/elasticsearch/reference/master/docker.html#_notes_for_production_use_and_defaults)
    used for the data and log dirs to uid:gid 1000:0, providing read/write access to the Elasticsearch process as required.

    `-e discovery.type=single-node` - sets the discovery type to `single-node`; otherwise Elasticsearch will not start
    caused by failed [Bootstrap Checks](https://www.elastic.co/guide/en/elasticsearch/reference/master/bootstrap-checks.html)
    upon startup.

    ```
    -p published=9200,target=9200,mode=host \
    -p published=9300,target=9300,mode=host \
    --endpoint-mode dnsrr \
    ```
    publishes the REST (`9200`) and the node communication (`9300`) port of Elasticsearch directly at the `<elk-node>`,
    [bypassing the routing mesh](https://docs.docker.com/engine/swarm/ingress/#bypass-the-routing-mesh), to enable
    access by clients outside the swarm. It is not required for running the Archive, because the Logstash and the
    Kibana container connects to Elasticsearch over the created overlay network.

    Bind mount `--mount type=bind,src=/etc/localtime,dst=/etc/localtime,readonly` and
    `--mount type=bind,src=/etc/timezone,dst=/etc/timezone,readonly` duplicates your host timezone inside the container.
    Otherwise the container timezone is UTC. **Attention:** If there is no `/etc/timezone` on the Elastic Stack node,
    you have to create one (e.g.: `$ echo "Europe/Vienna" > /etc/timezone`) before launching the container, otherwise
    the container will not start.
    
    Bind mount `--mount type=bind,src=/var/local/dcm4chee-arc/elasticsearch,/usr/share/elasticsearch/data` takes care
    to store the data in the specified host directory. It is initialized on first container start-up if it is not already
    present in the specified host directory. That ensures that the data does not get lost on deletion and re-creation
    of the Elasticsearch container.

3. ##### Deploy Kibana to the swarm

    Create a Swarm Service running Kibana on the Elastic Stack node, e.g:
    ```
    $ docker service create \
               --network dcm4chee_default \
               --name kibana \
               --constraint 'node.hostname == <elk-node>' \
               --mount type=bind,src=/etc/localtime,dst=/etc/localtime,readonly \
               --mount type=bind,src=/etc/timezone,dst=/etc/timezone,readonly \
               -d docker.elastic.co/kibana/kibana:7.17.0
    ```

    You have to replace `<elk-node>` by the hostname of the Elastic Stack node.

    You may enable accessing Kibana from any web browser without user authentication publishing the http port of Kibana
    to clients outside the swarm.
    
    Otherwise web browsers have to access Kibana via the Keycloak Proxy which provides the User Authentication against
    Keycloak and which forwards HTTP requests from authorized users to Kibana over the created overlay network.

    Bind mount `--mount type=bind,src=/etc/localtime,dst=/etc/localtime,readonly` and
    `--mount type=bind,src=/etc/timezone,dst=/etc/timezone,readonly` duplicates your host timezone inside the container.
    Otherwise the container timezone is UTC. **Attention:** If there is no `/etc/timezone` on the Elastic Stack node,
    you have to create one (e.g.: `$ echo "Europe/Vienna" > /etc/timezone`) before launching the container, otherwise
    the container will not start.

4. ##### Deploy Logstash to the swarm

    Create a Swarm Service running Logstash on the Elastic Stack node, e.g:
    ```
    $ docker service create \
               --network dcm4chee_default \
               --name logstash \
               --constraint 'node.hostname == <elk-node>' \
               -p published=12201,target=12201,protocol=udp,mode=host \
               -p published=8514,target=8514,protocol=udp,mode=host \
               -p published=8514,target=8514,mode=host \
               --endpoint-mode dnsrr \
               --mount type=bind,src=/etc/localtime,dst=/etc/localtime,readonly \
               --mount type=bind,src=/etc/timezone,dst=/etc/timezone,readonly \
               --mount type=bind,src=/var/local/dcm4chee-arc/logstash/filter-hashtree,dst=/usr/share/logstash/data/filter-hashtree \
               -d dcm4che/logstash-dcm4chee:7.17.0-14
    ```

    You have to replace `<elk-node>` by the hostname of the Elastic Stack node.

    ```
    -p published=12201,target=12201,protocol=udp,mode=host \
    -p published=8514,target=8514,protocol=udp,mode=host \
    -p published=8514,target=8514,mode=host \
    --endpoint-mode dnsrr \
    ```
    publishes the configured GELF Logger (`12201`) and Syslog (`8514`) port of Logstash directly at the `<elk-node>`,
    [bypassing the routing mesh](https://docs.docker.com/engine/swarm/ingress/#bypass-the-routing-mesh), to enable
    access by clients outside the swarm.
    Publishing the GELF Logger port is also required if other services have configured the [GELF Logging Driver](https://docs.docker.com/engine/admin/logging/gelf/)
    to log to Logstash. Keycloak and the Archive application connects to Logstash over the created overlay network,
    so they do not rely on that the ports are published.

    Bind mount `--mount type=bind,src=/etc/localtime,dst=/etc/localtime,readonly` and
    `--mount type=bind,src=/etc/timezone,dst=/etc/timezone,readonly` duplicates your host timezone inside the container.
    Otherwise the container timezone is UTC. **Attention:** If there is no `/etc/timezone` on the Elastic Stack node,
    you have to create one (e.g.: `$ echo "Europe/Vienna" > /etc/timezone`) before creating the service, otherwise the
    container will not start.

    Bind mount `--mount type=bind,src=/var/local/dcm4chee-arc/logstash/filter-hashtree,dst=/usr/share/logstash/data/filter-hashtree`
    takes care to store the file with the fingerprint of the last audit message - configurable by environment variable
    [HASH_FILE](https://github.com/dcm4che-dockerfiles/logstash-dcm4chee#hashtree_file) with default
    `/usr/share/logstash/data/filter-hashtree`- outside of the container to avoid to start a new hash tree on every
    re-creation of the container. **Attention:**  The file must already exist and must be writable by the logstash user
    of the container (uid=1000).

5. ##### Deploy OpenLDAP Server to the swarm

    Create a Swarm Service running the LDAP server on the Database node, e.g:
    ```
    $ docker service create \
               --network dcm4chee_default \
               --name ldap \
               --constraint 'node.hostname == <db-node>' \
               --log-driver gelf \
               --log-opt gelf-address=udp://<elk-node>:12201 \
               --log-opt tag=slapd \
               -p published=389,target=389,mode=host \
               --endpoint-mode dnsrr \
               -e STORAGE_DIR=/storage/fs1 \
               -e ARCHIVE_HOST=<arc-node> \
               -e SYSLOG_HOST=<elk-node> \
               -e SYSLOG_PORT=8514 \
               -e SYSLOG_PROTOCOL=TLS \
               --mount type=bind,src=/var/local/dcm4chee-arc/ldap,dst=/var/lib/openldap/openldap-data \
               --mount type=bind,src=/var/local/dcm4chee-arc/slapd.d,dst=/etc/openldap/slapd.d \
               -d dcm4che/slapd-dcm4chee:2.6.0-26.0
    ```

    You have to replace `<arc-node>`, `<db-node>` and `<elk-node>` by the hostnames of the Archive, the Database and
    the Elastic Stack node.

    ```
    --log-driver gelf \
    --log-opt gelf-address=udp://logstash:12201 \
    --log-opt tag=slapd \
    ```
    configures the [GELF Logging Driver](https://docs.docker.com/engine/admin/logging/gelf/) for the service. 

    ```
    -p published=389,target=389,mode=host \
    --endpoint-mode dnsrr \
    ```
    publishes ldap port `389` directly at the `<db-node>`, [bypassing the routing mesh](https://docs.docker.com/engine/swarm/ingress/#bypass-the-routing-mesh),
    to enable access by LDAP clients outside the swarm. It is not required for running the Archive, because the Archive
    container connects the LDAP port of the LDAP server container over the created overlay network.

    `-e STORAGE_DIR=/storage/fs1` specifies `/storage/fs1` (default: `/opt/wildfly/standalone/data/fs1`) as path of the
    directory - inside of the Archive container - where the Archive stores received DICOM objects.

    ```
    -e SYSLOG_HOST=logstash
    -e SYSLOG_PORT=8514
    -e SYSLOG_PROTOCOL=TLS
    ```
    specifies to emit audit logs to the Logstash container, using TLS (default: UDP).

    Bind mount `--mount type=bind,src=/var/local/dcm4chee-arc/ldap,dst=/var/lib/openldap` and
    `--mount type=bind,src=/var/local/dcm4chee-arc/slapd.d,dst=/etc/openldap/slapd.d` takes care to store the LDAP database
    and the OpenLDAP server configuration in the specified host directories. They are initialized on first container
    start-up if they are not already present in the specified host directories. That ensures that changes on the
    Archive configuration does not get lost on deletion and re-creation of the OpenLDAP Server container.

6. ##### Deploy Keycloak Authentication Server to the swarm

    Create a Swarm Service running preconfigured Keycloak Authentication Server on the Archive node, e.g:
    ```
    $ docker service create \
               --network dcm4chee_default \
               --name keycloak \
               --constraint 'node.hostname == <arc-node>' \
               --log-driver gelf \
               --log-opt gelf-address=udp://<elk-node>:12201 \
               --log-opt tag=keycloak \
               -p published=8880,target=8880,mode=host \
               -p published=8843,target=8843,mode=host \
               -p published=8990,target=8990,mode=host \
               -p published=8993,target=8993,mode=host \
               --endpoint-mode dnsrr \
               -e HTTP_PORT=8880 \
               -e HTTPS_PORT=8843 \
               -e MANAGEMENT_HTTP_PORT=8990 \
               -e MANAGEMENT_HTTPS_PORT=8993 \
               -e LOGSTASH_HOST=logstash \
               -e KEYCLOAK_WAIT_FOR="ldap:389 logstash:8514" \
               --mount type=bind,src=/etc/localtime,dst=/etc/localtime,readonly \
               --mount type=bind,src=/etc/timezone,dst=/etc/timezone,readonly \
               --mount type=bind,src=/var/local/dcm4chee-arc/keycloak,dst=/opt/keycloak/standalone \
               -d dcm4che/keycloak:16.1.1
    ```

    You have to replace `<arc-node>`  and `<elk-node>` by the hostnames of the Archive and the Elastic Stack node.

    ```
    --log-driver gelf \
    --log-opt gelf-address=udp://<elk-node>:12201 \
    --log-opt tag=keycloak \
    ```
    configures the [GELF Logging Driver](https://docs.docker.com/engine/admin/logging/gelf/) for the service. 

    ```
    -p published=8880,target=8880,mode=host \
    -p published=8843,target=8843,mode=host \
    -p published=8990,target=8990,mode=host \
    -p published=8993,target=8993,mode=host \
    --endpoint-mode dnsrr \
    ```
    publishes the http (`8880`) and https (`8843`) port of Keycloak and the http (`8990`) and https (`8993`) port of the
    WildFly Administration Console directly at the `<arc-node>`, [bypassing the routing mesh](https://docs.docker.com/engine/swarm/ingress/#bypass-the-routing-mesh),
    to enable access by http(s) clients outside the swarm.

    That port numbers are set by
    ```
    -e HTTP_PORT=8880 \
    -e HTTPS_PORT=8843 \
    -e MANAGEMENT_HTTP_PORT=8990 \
    -e MANAGEMENT_HTTPS_PORT=8993 \
     ```
    to avoid collisions with the http(s) ports used by Wildfly with the deployed dcm4che Archive 5 application by default.

    If you set the environment variables `LDAP_BASE_DN`, `LDAP_ROOTPASS` for the LDAP service, you have to set
    that environment variables also for the Keycloak service. Otherwise Keycloak will fail to connect to the LDAP
    Server. 

    `-e KEYCLOAK_WAIT_FOR="ldap:389 logstash:8514"` delays the start of Keycloak until OpenLDAP and Logstash are
    listening on the specified port.

    Bind mount `--mount type=bind,src=/etc/localtime,dst=/etc/localtime,readonly` and
    `--mount type=bind,src=/etc/timezone,dst=/etc/timezone,readonly` duplicates your host timezone inside the container.
    Otherwise the container timezone is UTC. **Attention:** If there is no `/etc/timezone` on the Archive node,
    you have to create one (e.g.: `$ echo "Europe/Vienna" > /etc/timezone`) before creating the service, otherwise the
    container will not start.

    Bind mount `--mount type=bind,src=/var/local/dcm4chee-arc/keycloak,dst=/opt/keycloak/standalone` takes care to
    store the Keycloak server configuration in the specified host directory. It is initialized on first container
    start-up if it is not already present in the specified host directory. That ensures that the data does not get lost
    on deletion and re-creation of the Keycloak Server container.

    For further available environment variables of the Keycloak container see
    https://github.com/dcm4che-dockerfiles/keycloak#environment-variables.

7. ##### Deploy PostgreSQL Server to the swarm

    Create a Swarm Service running PostgreSQL on the Database node, e.g:
    ```
    $ docker service create \
               --network dcm4chee_default \
               --name db \
               --constraint 'node.hostname == <db-node>' \
               --log-driver gelf \
               --log-opt gelf-address=udp://logstash:12201 \
               --log-opt tag=postgres \
               -p published=5432,target=5432,mode=host \
               --endpoint-mode dnsrr \
               -e POSTGRES_DB=pacsdb \
               -e POSTGRES_USER=pacs \
               -e POSTGRES_PASSWORD=pacs \
               --mount type=bind,src=/etc/localtime,dst=/etc/localtime,readonly \
               --mount type=bind,src=/etc/timezone,dst=/etc/timezone,readonly \
               --mount type=bind,src=/var/local/dcm4chee-arc/db,dst=/var/lib/postgresql/data \
               -d dcm4che/postgres-dcm4chee:14.2-26
    ```

    You have to replace `<db-node>` and `<elk-node>` by the hostnames of the Database and the Elastic Stack node.

    ```
    --log-driver gelf \
    --log-opt gelf-address=udp://<elk-node>:12201 \
    --log-opt tag=postgres \
    ```
    configures the [GELF Logging Driver](https://docs.docker.com/engine/admin/logging/gelf/) for the service. 

    ```
    -p published=5432,target=5432,mode=host \
    --endpoint-mode dnsrr \
    ```
    publishes the PostgreSQL Server port `5432` directly at the <db-node>, [bypassing the routing mesh](https://docs.docker.com/engine/swarm/ingress/#bypass-the-routing-mesh),
    to enable access by PostgreSQL clients outside the swarm. It is not required for running the Archive, because the
    Archive container connects the Server port of the PostgreSQL Server container over the created overlay network.
    
    ```
    -e POSTGRES_DB=pacsdb \
    -e POSTGRES_USER=pacs \
    -e POSTGRES_PASSWORD=pacs \
    ```
    set the name of the database, a user and its password.
    
    For further available environment variables of the PostgreSQL container see
    https://github.com/dcm4che-dockerfiles/postgres-dcm4chee#environment-variables.

    Bind mount `--mount type=bind,src=/etc/localtime,dst=/etc/localtime,readonly` and
    `--mount type=bind,src=/etc/timezone,dst=/etc/timezone,readonly` duplicates your host timezone inside the container.
    Otherwise the container timezone is UTC. **Attention:** If there is no `/etc/timezone` on the Database node,
    you have to create one (e.g.: `$ echo "Europe/Vienna" > /etc/timezone`) before creating the service, otherwise the
    container will not start.

    Bind mount `--mount type=bind,src=/var/local/dcm4chee-arc/db,dst=/var/lib/postgresql/data` takes care to store the
    database in the specified host directory. It is initialized on first container start-up if it is not already
    present in the specified host directory. That ensures that the data does not get lost on deletion and re-creation
    of the PostgreSQL Server container.

8. ##### Deploy Wildfly with dcm4che Archive 5 to the swarm

    Create a Swarm Service running Wildfly with deployed dcm4che Archive 5 application on the Archive node, e.g:
    ```
    $ docker service create \
               --network dcm4chee_default \
               --name arc \
               --constraint 'node.hostname == <arc-node>' \
               --log-driver gelf \
               --log-opt gelf-address=udp://logstash:12201 \
               --log-opt tag=dcm4chee-arc \
               -p published=8080,target=8080,mode=host \
               -p published=8443,target=8443,mode=host \
               -p published=9990,target=9990,mode=host \
               -p published=9993,target=9993,mode=host \
               -p published=11112,target=11112,mode=host \
               -p published=2762,target=2762,mode=host \
               -p published=2575,target=2575,mode=host \
               -p published=12575,target=12575,mode=host \
               --endpoint-mode dnsrr \
               -e POSTGRES_DB=pacsdb \
               -e POSTGRES_USER=pacs \
               -e POSTGRES_PASSWORD=pacs \
               -e LOGSTASH_HOST=logstash \
               -e WILDFLY_WAIT_FOR='ldap:389 db:5432 logstash:8514' \
               -e WILDFLY_CHOWN='/opt/wildfly/standalone /storage' \
               -e AUTH_SERVER_URL=https://<arc-node>:8843/auth \
               --mount type=bind,src=/etc/localtime,dst=/etc/localtime,readonly \
               --mount type=bind,src=/etc/timezone,dst=/etc/timezone,readonly \
               --mount type=bind,src=/var/local/dcm4chee-arc/wildfly,dst=/opt/wildfly/standalone \
               --mount type=bind,src=/var/local/dcm4chee-arc/storage,dst=/storage \
               -d dcm4che/dcm4chee-arc-psql:5.26.0-secure
    ```

    You have to replace `<arc-node>`  and `<elk-node>` by the hostnames of the Archive and the Elastic Stack node.

    ```
    --log-driver gelf \
    --log-opt gelf-address=udp://<elk-node>:12201 \
    --log-opt tag=dcm4chee-arc \
    ```
    configures the [GELF Logging Driver](https://docs.docker.com/engine/admin/logging/gelf/) for the service. 

    ```
    -p published=8080,target=8080,mode=host \
    -p published=8443,target=8443,mode=host \
    -p published=9990,target=9990,mode=host \
    -p published=9993,target=9993,mode=host \
    -p published=11112,target=11112,mode=host \
    -p published=2762,target=2762,mode=host \
    -p published=2575,target=2575,mode=host \
    -p published=12575,target=12575,mode=host \
    --endpoint-mode dnsrr \
    ```
    publishes the http (`8080`) and https (`8443`) port of the web server and the http (`9990`) and the https (`9993`)
    port of the WildFly Administration Console, and the DICOM (`11112`), DICOM TLS (`2762`), HL7 (`2575`) and
    HL7 TLS (`12575`) port of the Archive application directly at the `<arc-node>`, [bypassing the routing mesh](https://docs.docker.com/engine/swarm/ingress/#bypass-the-routing-mesh),
    to enable access by http(s) clients, DICOM applications and HL7 senders outside the swarm.

    The environment variables:
    ```
    -e POSTGRES_DB=pacsdb \
    -e POSTGRES_USER=pacs \
    -e POSTGRES_PASSWORD=pacs \
    ```
    set database name, user and its password to connect to the PostgreSQL server, which have to match with the values
    specified for the PostgreSQL Server container. Otherwise the Archive application will fail to connect to the
    PostgreSQL server.
    
    If you set the environment variables `LDAP_BASE_DN`, `LDAP_ROOTPASS` or `ARCHIVE_DEVICE_NAME` for the
    LDAP server container, you have to set that environment variables also for the Archive container. Otherwise
    the Archive application will fail to connect to the LDAP Server or will not find its configuration in the
    LDAP directory. 

    `-e WILDFLY_WAIT_FOR='ldap:389 db:5432 logstash:8514'` delays the start of WildFly until OpenLDAP slapd, PostgreSQL
    are and Logstash are listening on the specified ports.

    `-e WILDFLY_CHOWN="/opt/wildfly/standalone /storage"` takes care that the system user running WilfFly in the
    Archive container has write access to the Wildfly configuration and the Archive Storage directory - as specified by
    `-e STORAGE_DIR=/storage/fs1` of the LDAP container.

    `-e AUTH_SERVER_URL=https://<arc-node>:8843/auth` - you have to replace `<arc-node>` by the hostname of
    the Archive Node, which must be resolvable by your DNS server - specifies Keycloak to redirect requests from not
    logged in users to Keycloak's Login Page.

    If you set the environment variables `REALM_NAME` or `SSL_REQUIRED` for the Keycloak server container, you have to
    set that environment variables also for the Archive container. Otherwise the background out of band REST invocation
    to Keycloak for user authorization will fail.

    If you want to run more than one Archive container, you have to specify different values for environment variable
    `UI_CLIENT_ID` (default: `dcm4chee-arc-ui`), and register each of the Archive UIs in Keycloak.

    For further available environment variables of the Archive container see
    https://github.com/dcm4che-dockerfiles/dcm4chee-arc-psql#environment-variables.

    Bind mount `--mount type=bind,src=/etc/localtime,dst=/etc/localtime,readonly` and
    `--mount type=bind,src=/etc/timezone,dst=/etc/timezone,readonly` duplicates your host timezone inside the container.
    Otherwise the container timezone is UTC. **Attention:** If there is no `/etc/timezone` on the Archive node,
    you have to create one (e.g.: `$ echo "Europe/Vienna" > /etc/timezone`) before creating the service, otherwise the
    container will not start.

    Bind mount `--mount type=bind,src=/var/local/dcm4chee-arc/wildfly,dst=/opt/wildfly/standalone` takes care to store
    the Wildfly server configuration in the specified host directory. It is initialized on first container start-up if
    it is not already present in the specified host directory. That ensures that the data does not get lost on deletion
    and re-creation of the Archive Server container.

    Bind mount `--mount type=bind,src=/var/local/dcm4chee-arc/storage,dst=/storage` takes care that received
    DICOM objects stored to `/storage/fs1`  - as specified by `-e STORAGE_DIR=/storage/fs1` of the LDAP container -
    are actually stored in the specified host directory to ensure that the stored DICOM objects does not get lost on
    deletion and re-creation of the Archive Server container.

9. ##### Register the Archive UI as OIDC client in Keycloak

    Sign in with User/Password `root`/`changeit` at the Realm Admin Console of Keycloak at
    `https://node1:8843/auth/admin/dcm4che/console` - you have to replace `<arc-node>` by the hostname of
    the Archive Node. If you changed the default realm name: `dcm4che` by environment variable `REALM_NAME` for the
    Keycloak and the Archive Container, you also have to replace `dcm4che` by the that value in the URL.

    [Create an OIDC client](http://www.keycloak.org/docs/latest/server_admin/index.html#oidc-clients) with 
    `dcm4chee-arc-ui` - or the value you specified as `UI_CLIENT_ID` for the Archive container - as `Client ID`
    and `https://<arc-node>:8443/dcm4chee-arc/ui2` as `Root URL`.

    If you want to be able to access the Archive UI also at `http://<arc-node>:8080/dcm4chee-arc/ui2`, you have to
    add `http://<arc-node>:8080/dcm4chee-arc/ui2/*` as `Valid Redirect URI` and `http://<arc-node>:8080` as
    `Web Origin` in the client `Settings` tab:

    ![](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/keycloak-client-dcm4chee-arc-ui.png)


10. ##### Register the WildFly Administration Console as OIDC client in Keycloak

    Access to the [Wildfly Adminstration Console is also protected with Keycloak](https://docs.jboss.org/author/display/WFLY/Protecting+Wildfly+Adminstration+Console+With+Keycloak).

    You have to create another OIDC client with `wildfly-console` - or the value you specified as `WILDFLY_CONSOLE` for
    the Archive container - as `Client ID` and `https://<arc-node>:9993/console` as `Root URL`.

    Because requests to the http (`9990`) port of the Wildfly Adminstration Console are redirected to the https (`9993`)
    port, there is **no** need to add also `http://<arc-node>:9993/console` as `Valid Redirect URI` in the client
    `Settings` tab.

    Only users with role `ADMINISTRATOR` are permitted to access the WildFly Administration Console.

    Sign out, before verifying that accessing the WildFly Administration Console at `http://<arc-host>:9990` or
    `https://<arc-node>:9993` will redirect you to the Log in page of Keycloak. You may sign in with User/Password
    `root`/`changeit`.


11. ##### Register Keycloak Gatekeeper as OIDC client in Keycloak

    Sign in with User/Password `root`/`changeit` at the Realm Admin Console of Keycloak at
    `https://<arc-node>:8843/auth/admin/dcm4che/console` - you have to replace _\<docker-host>_ by the hostname of
    the docker host. If you changed the default realm name: `dcm4che` by environment variable `REALM_NAME` for the
    Keycloak, the Keycloak Proxy and the Archive Container, you also have to replace `dcm4che` by the that value in
    the URL.

    [Create an OIDC client](http://www.keycloak.org/docs/latest/server_admin/index.html#oidc-clients) with (e.g.)
    `kibana` as `Client ID` and `https://<arc-node>:8643` as `Root URL` and change the `Access Type` to
    `confidential` in the client `Settings` tab:

    ![](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/keycloak-client-kibana.png).

    After saving by clicking the `Save` button, switch to the turning up `Credentials` tab and copy the `Secret` to
    for passing it as environment variable `PROXY_CLIENT_SECRET` to Keycloak Gatekeeper container as described
    [below](#deploy-keycloak-gatekeeper-securing-kibana-to-the-swarm).
    
    As workaround for a [known issue in current Authentication Server](https://www.keycloak.org/docs/12.0/securing_apps/index.html#known-issues)
    you also have to switch to the `Mappers` tab to create a `Protocol Mapper` with `Audience` as `Mapper Type`
    and the used `Client ID` (e.g.: `kibana`) as `Included Client Audience` with any (e.g.: `audience`) `Name`:

    ![](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/keycloak-client-kibana-mapper.png).

12. ##### Deploy Keycloak Gatekeeper securing Kibana to the swarm

    Create a Swarm Service running Keycloak Gatekeeper securing Kibana into the created network, e.g:
    ```
    $ docker run service create \
               --network dcm4chee_default \
               --name keycloak-gatekeeper \
               --constraint 'node.hostname == <arc-node>' \
               --log-driver gelf \
               --log-opt gelf-address=udp://<elk-node>:12201 \
               --log-opt tag=keycloak-gatekeaper \
               -p published=8643,target=8643,mode=host \
               --endpoint-mode dnsrr \
               -e PROXY_LISTEN=:8643
               -e PROXY_REDIRECTION_URL=https://<arc-node>:8643
               -e PROXY_UPSTREAM_URL=http://kibana:5601
               -e PROXY_DISCOVERY_URL=https://keycloak:8843/auth/realms/dcm4che
               -e PROXY_CLIENT_ID=kibana
               -e PROXY_CLIENT_SECRET=968956a3-582b-4f8c-9d09-249fc9f74c35
               -e PROXY_ENCRYPTION_KEY=AgXa7xRcoClDEU0ZDSH4X0XhL5Qy2Z2j
               -d dcm4che/keycloak-gatekeeper:10.0.1 \
               --openid-provider-timeout=120s \
               --tls-cert=/etc/certs/cert.pem \
               --tls-private-key=/etc/certs/key.pem \
               --skip-openid-provider-tls-verify=true \
               --enable-refresh-tokens=true \
               --resources=uri=/*|roles=auditlog
    ```
    You have to replace `<arc-node>` and `<elk-node>` by the hostnames of the Archive and the Elastic Stack node.

    ```
    --log-driver gelf \
    --log-opt gelf-address=udp://<docker-host>:12201 \
    --log-opt tag=keycloak-gatekeeper \
    ```
    configures the [GELF Logging Driver](https://docs.docker.com/engine/admin/logging/gelf/) for the container.

    ```
    -p published=8643,target=8643,mode=host \
    --endpoint-mode dnsrr \
    ```
    publishes the https (`8643`) port of the Keycloak Gatekeeper from the container to the host, [bypassing the routing mesh](https://docs.docker.com/engine/swarm/ingress/#bypass-the-routing-mesh),
    to enable connections from external https clients to the Keycloak Gatekeeper, which have to match with
    - `-e PROXY_LISTEN=:8643` - the port to be listening, and with the port of 
    - `-e PROXY_REDIRECTION_URL=https://<docker-host>:8643` - the redirection URL for the Keycloak Authentication
      Server callback URL - you have to replace _\<docker-host>_ by the hostname of the docker host, which must be
      resolvable by your DNS server.
    - `-e PROXY_UPSTREAM_URL=http://kibana:5601` - specifies Kibana https URL as upstream endpoint,
    - `-e PROXY_DISCOVERY_URL=https://<docker-host>:8843/auth/realms/dcm4che` - specifies the discovery URL to
      retrieve the OpenID configuration from the Keycloak Authentication Server,
    - `-e PROXY_CLIENT_ID=<client-id>` - specifies the Client ID (e.g. `kibana`) used to authenticate to the Keycloak
      Authentication Server,
    - `-e PROXY_CLIENT_SECRET=968956a3-582b-4f8c-9d09-249fc9f74c35` - specifies the Client Secret used to authenticate
      to the Keycloak Authentication Server. If you configured the client with `Access Type: confidential`, the value
      must match with the value from the `Credentials` tab for the OIDC client in the Realm Admin Console of Keycloak.
      If you configured the client with `Access Type: public`, you can (and have to) specify an arbitrary value.,
    - `-e PROXY_ENCRYPTION_KEY=AgXa7xRcoClDEU0ZDSH4X0XhL5Qy2Z2j` - specifies an arbitrary encryption key used to
      encrypt the session state,
    - `--openid-provider-timeout=120s` - specifies timeout for retrieve of the OpenID configuration from Keycloak
      Authentication Server (which may takes significantly longer to startup than the Keycloak Gatekeeper),
    - `--tls-cert=/etc/certs/cert.pem`, `--tls-private-key=/etc/certs/key.pem` - specifies path to TLS certificate
      and private key to use for TLS support - you may replace the included sample certificate/key:  
      ![](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/cert.png)
      by a (mapped in) certificate/key which Common Name and/or Subject Alt Name matches the host name and which is
      signed by a trusted issuer to avoid the security warning of Web Browsers connecting to Keycloak Gatekeeper.
    - `--skip-openid-provider-tls-verify=true` - to skip the verification of the TLS communication with the Keycloak
      Authentication Server - which is necessary, if the certificate used by the Keycloak Authentication Server (also)
      does not match the host name or is not signed by a trusted issuer.
    - `--enable-refresh-tokens=true` - to enable refresh tokens
    - `--resources=uri=/*|roles=auditlog` - to require users must be authenticated and have the role `auditlog`
      assigned for all http methods on any URL of Kibana.

    ```
    $ docker run --rm dcm4che/keycloak-gatekeeper:10.0.1 help
    ```
    will show all available environment variables and command options. See also [Keycloak Gatekeeper](https://www.keycloak.org/docs/latest/securing_apps/index.html#_keycloak_generic_adapter)
    in the [Securing Applications and Services Guide](https://www.keycloak.org/docs/latest/securing_apps/index.html) of
    [Keycloak](https://www.keycloak.org) for more information about configuration options of Keycloak Gatekeeper.

13. ##### List services and containers

    ```console
    $ docker service ls
    ID                  NAME                     MODE                REPLICAS            IMAGE                                                 PORTS
    26xg4sn0vb0q        arc                      replicated          1/1                 dcm4che/dcm4chee-arc-psql:5.26.0-secure               *:8080->8080/tcp,*:8443->8443/tcp,*:9990->9990/tcp,*:11112->11112/tcp,*:2575->2575/tcp
    dtksw5sv18xt        keycloak                 replicated          1/1                 dcm4che/keycloak:16.1.1                               *:8880->8880/tcp,*:8843->8843/tcp,*:8990->8990/tcp
    jt50ort8c7qw        ldap                     replicated          1/1                 dcm4che/slapd-dcm4chee:2.6.0-26.0                     *:389->389/tcp
    ku6wx87ap9y9        keycloak-gatekeeper      replicated          1/1                 dcm4che/keycloak-gatekeeper:10.0.1                    *:8643->8643/tcp
    pkkqh4zvvop0        logstash                 replicated          1/1                 dcm4che/logstash-dcm4chee:7.17.0-14                   *:12201->12201/udp,*:8514->8514/udp,*:8514->8514/tcp
    rn7n79g36u30        db                       replicated          1/1                 dcm4che/postgres-dcm4chee:14.2-26                     *:5432->5432/tcp
    v991z4viy2cn        elasticsearch            replicated          1/1                 docker.elastic.co/elasticsearch/elasticsearch:7.17.0  *:9200->9200/tcp,*:9300->9300/tcp
    xubeh4sbhm8n        kibana                   replicated          1/1                 docker.elastic.co/kibana/kibana:7.17.0                *:5601->5601/tcp
    ```

    ```console
    $ docker service ps elasticsearch kibana logstash ldap keycloak keycloak-gatekeeper db arc
    ID                  NAME                       IMAGE                                                 NODE                DESIRED STATE       CURRENT STATE                   ERROR                       PORTS
    76janjrnoca8        elasticsearch.1            docker.elastic.co/elasticsearch/elasticsearch:7.17.0  elk-node            Running             Running 4 minutes ago                                
    nqfj2jw1zosw        arc.1                      dcm4che/dcm4chee-arc-psql:5.26.0-secure               arc-node            Running             Running 4 minutes ago                                       
    9w2osm5k7dqy        db.1                       dcm4che/postgres-dcm4chee:14.2-26                     db-node             Running             Running about a minute ago                                  
    829g3b2jtm5m        keycloak-gatekeeper.1      dcm4che/keycloak-gatekeeper:10.0.1                    arc-node            Running             Running about a minute ago                                  
    117jw1w92pjr        keycloak.1                 dcm4che/keycloak:16.1.1                               arc-node            Running             Running 4 minutes ago                                       
    x0f08a5i4x4q        ldap.1                     dcm4che/slapd-dcm4chee:2.6.0-26.0                     db-node             Running             Running about a minute ago                                  
    mxbin0wv2h7s        logstash.1                 dcm4che/logstash-dcm4chee:7.17.0-14                   elk-node            Running             Running about a minute ago                                  
    qfj2x7ny6p0d        kibana.1                   docker.elastic.co/kibana/kibana:7.17.0                elk-node            Running             Running about a minute ago                                  
    ```

14. ##### You may stop services by
    ```
    $ docker service scale elasticsearch=0 kibana=0 logstash=0 ldap=0 keycloak=0 keycloak-gatekeeper=0 db=0 arc=0
    ```
    and re-start services by
    ```
    $ docker service scale elasticsearch=1 kibana=1 logstash=1 ldap=1 keycloak=1 keycloak-gatekeeper=1 db=1 arc=1
    ```

15. ##### You may delete services from the swarm by
    ```
    $ docker service rm elasticsearch kibana logstash ldap keycloak keycloak-gatekeeper db arc
    ```

    You may delete the created overlay network by
    ```
    $ docker network rm dcm4chee_default
    ```

16. ##### You may delete the swarm by

    Run on each of the 2 worker nodes;
    ```console
    $ docker swarm leave
    Node left the swarm.
    ```
    
    Run on the manager node:
    ```console
    $ docker swarm leave -f
    Node left the swarm.
    ```

### Use [Docker Stack](https://docs.docker.com/engine/reference/commandline/stack/)

Alternatively to [Docker Service](#use-docker-service) one may use
[Docker Stack](https://docs.docker.com/engine/reference/commandline/stack/) to deploy all 8 services:

1. ##### Specify the services in a configuration file [`docker-compose.yml`](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/docker/docker-compose.yml) (e.g.):
    ```yaml
    version: "3.5"
    services:
      elasticsearch:
        image: docker.elastic.co/elasticsearch/elasticsearch:7.17.0
        environment:
          ES_JAVA_OPTS: -Xms1024m -Xmx1024m
          TAKE_FILE_OWNERSHIP: 1
          discovery.type: single-node
        logging:
          driver: json-file
          options:
            max-size: "10m"
        ports:
          - target: 9200
            published: 9200
            protocol: tcp
            mode: host
          - target: 9300
            published: 9300
            protocol: tcp
            mode: host
        volumes:
          - /etc/localtime:/etc/localtime:ro
          - /etc/timezone:/etc/timezone:ro
          - /var/local/dcm4chee-arc/elasticsearch:/usr/share/elasticsearch/data
        deploy:
          endpoint_mode: dnsrr
          placement:
            constraints: [node.hostname == <elk-node>]
      kibana:
        image: docker.elastic.co/kibana/kibana:7.17.0
        logging:
          driver: json-file
          options:
            max-size: "10m"
        ports:
          - target: 5601
            published: 5601
            protocol: tcp
            mode: host
        volumes:
          - /etc/localtime:/etc/localtime:ro
          - /etc/timezone:/etc/timezone:ro
        deploy:
          endpoint_mode: dnsrr
          placement:
            constraints: [node.hostname == <elk-node>]
      logstash:
        image: dcm4che/logstash-dcm4chee:7.17.0-14
        logging:
          driver: json-file
          options:
            max-size: "10m"
        ports:
          - target: 12201
            published: 12201
            protocol: udp
            mode: host
          - target: 8514
            published: 8514
            protocol: udp
            mode: host
          - target: 8514
            published: 8514
            protocol: tcp
            mode: host
        volumes:
          - /etc/localtime:/etc/localtime:ro
          - /etc/timezone:/etc/timezone:ro
          - /var/local/dcm4chee-arc/logstash/filter-hashtree:/usr/share/logstash/data/filter-hashtree
        deploy:
          endpoint_mode: dnsrr
          placement:
            constraints: [node.hostname == <elk-node>]
      ldap:
        image: dcm4che/slapd-dcm4chee:2.6.0-26.0
        logging:
          driver: gelf
          options:
            gelf-address: "udp://<elk-node>:12201"
            tag: ldap
        ports:
          - target: 389
            published: 389
            protocol: tcp
            mode: host
        env_file: docker-compose.env
        volumes:
          - /var/local/dcm4chee-arc/ldap:/var/lib/openldap/openldap-data
          - /var/local/dcm4chee-arc/slapd.d:/etc/openldap/slapd.d
        deploy:
          endpoint_mode: dnsrr
          placement:
            constraints: [node.hostname == <db-node>]
      keycloak:
        image: dcm4che/keycloak:16.1.1
        logging:
          driver: gelf
          options:
            gelf-address: "udp://<elk-node>:12201"
            tag: keycloak
        ports:
          - target: 8880
            published: 8880
            protocol: tcp
            mode: host
          - target: 8843
            published: 8843
            protocol: tcp
            mode: host
          - target: 8990
            published: 8990
            protocol: tcp
            mode: host
          - target: 8993
            published: 8993
            protocol: tcp
            mode: host
        env_file: docker-compose.env
        environment:
          HTTP_PORT: 8880
          HTTPS_PORT: 8843
          MANAGEMENT_HTTP_PORT: 8990
          MANAGEMENT_HTTP_PORTS: 8993
          LOGSTASH_HOST: logstash
          KEYCLOAK_WAIT_FOR: ldap:389 logstash:8514
        volumes:
          - /etc/localtime:/etc/localtime:ro
          - /etc/timezone:/etc/timezone:ro
          - /var/local/dcm4chee-arc/keycloak:/opt/keycloak/standalone
        deploy:
          endpoint_mode: dnsrr
          placement:
            constraints: [node.hostname == <arc-node>]
      keycloak-gatekeeper:
        image: dcm4che/keycloak-gatekeeper:10.0.1
        logging:
          driver: gelf
          options:
            gelf-address: "udp://<elk-node>:12201"
            tag: keycloak-gatekeeper
        ports:
          - target: 8643
            published: 8643
            protocol: tcp
            mode: host
        environment:
          PROXY_LISTEN: :8643
          PROXY_REDIRECTION_URL: https://<arc-node>:8643
          PROXY_UPSTREAM_URL: http://kibana:5601
          PROXY_DISCOVERY_URL: https://keycloak:8843/auth/realms/dcm4che
          PROXY_CLIENT_ID: kibana
          PROXY_CLIENT_SECRET: 968956a3-582b-4f8c-9d09-249fc9f74c35
          PROXY_ENCRYPTION_KEY: AgXa7xRcoClDEU0ZDSH4X0XhL5Qy2Z2j
        command:
          - "--openid-provider-timeout=120s"
          - "--tls-cert=/etc/certs/cert.pem"
          - "--tls-private-key=/etc/certs/key.pem"
          - "--skip-openid-provider-tls-verify=true"
          - "--enable-refresh-tokens=true"
          - "--resources=uri=/*|roles=auditlog"
        deploy:
          endpoint_mode: dnsrr
          placement:
            constraints: [node.hostname == <arc-node>]
      db:
        image: dcm4che/postgres-dcm4chee:14.2-26
        logging:
          driver: gelf
          options:
            gelf-address: "udp://<elk-node>:12201"
            tag: postgres
        ports:
          - target: 5432
            published: 5432
            protocol: tcp
            mode: host
        env_file: docker-compose.env
        volumes:
          - /etc/localtime:/etc/localtime:ro
          - /etc/timezone:/etc/timezone:ro
          - /var/local/dcm4chee-arc/db:/var/lib/postgresql/data
        deploy:
          endpoint_mode: dnsrr
          placement:
            constraints: [node.hostname == <db-node>]
     arc:
        image: dcm4che/dcm4chee-arc-psql:5.26.0-secure
        logging:
          driver: gelf
          options:
            gelf-address: "udp://<elk-node>:12201"
            tag: dcm4chee-arc
        ports:
          - target: 8080
            published: 8080
            protocol: tcp
            mode: host
          - target: 8443
            published: 8443
            protocol: tcp
            mode: host
          - target: 9990
            published: 9990
            protocol: tcp
            mode: host
          - target: 9993
            published: 9993
            protocol: tcp
            mode: host
          - target: 11112
            published: 11112
            protocol: tcp
            mode: host
          - target: 2762
            published: 2762
            protocol: tcp
            mode: host
          - target: 2575
            published: 2575
            protocol: tcp
            mode: host
          - target: 12575
            published: 12575
            protocol: tcp
            mode: host
        env_file: docker-compose.env
        environment:
          LOGSTASH_HOST: logstash
          WILDFLY_CHOWN: /opt/wildfly/standalone /storage
          WILDFLY_WAIT_FOR: ldap:389 db:5432 logstash:8514
        volumes:
          - /etc/localtime:/etc/localtime:ro
          - /etc/timezone:/etc/timezone:ro
          - /var/local/dcm4chee-arc/wildfly:/opt/wildfly/standalone
          - /var/local/dcm4chee-arc/storage:/storage
        deploy:
          endpoint_mode: dnsrr
          placement:
            constraints: [node.hostname == <arc-node>]
    ```

    You have to replace `<arc-node>`, `<db-node>` and `<elk-node>`  by the hostnames of the Archive, Database
    and Elastic Stack node.


2. ##### Specify the environment variables in the referenced file [`docker-compose.env`](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/docker/docker-compose.env) (e.g.):
    ```INI
    LOGSTASH_HOST=logstash
    SYSLOG_HOST=logstash
    SYSLOG_PORT=8514
    SYSLOG_PROTOCOL=TLS
    STORAGE_DIR=/storage/fs1
    POSTGRES_DB=pacsdb
    POSTGRES_USER=pacs
    POSTGRES_PASSWORD=pacs
    AUTH_SERVER_URL=https://<arc-node>:8843/auth
    ```
    you have to replace `<arc-node>` by the hostname of the Archive node, which must be resolvable by your DNS server.

3. ##### Deploy all 8 services to the swarm by invoking
    ```console
    $ docker stack deploy -c docker-compose.yml dcm4chee
    Creating network dcm4chee_default
    Creating service dcm4chee_elasticsearch
    Creating service dcm4chee_kibana
    Creating service dcm4chee_logstash
    Creating service dcm4chee_ldap
    Creating service dcm4chee_keycloak
    Creating service dcm4chee_keycloak-gatekeeper
    Creating service dcm4chee_db
    Creating service dcm4chee_arc
    ```

    in the directory containing docker-compose.yml and docker-compose.env.

4. ##### List services and containers
    ```console
    $ docker stack services dcm4chee
    ID                  NAME                           MODE                REPLICAS            IMAGE                                                    PORTS
    0nlodmc3exg4        dcm4chee_keycloak-gatekeeper   replicated          1/1                 dcm4che/keycloak-gatekeeper:10.0.1                       *:8643->8643/tcp
    7jr7svjz7vur        dcm4chee_elasticsearch         replicated          1/1                 docker.elastic.co/elasticsearch/elasticsearch:7.17.0     *:9200->9200/tcp,*:9300->9300/tcp
    7xqwpuddf36m        dcm4chee_keycloak              replicated          1/1                 dcm4che/keycloak:16.1.1                                  *:8843->8843/tcp,*:8880->8880/tcp,*:8990->8990/tcp,*:8993->8993/tcp
    a308pzkzyeut        dcm4chee_arc                   replicated          1/1                 dcm4che/dcm4chee-arc-psql:5.26.0-secure                  *:2575->2575/tcp,*:8080->8080/tcp,*:8443->8443/tcp,*:9990->9990/tcp,*:9993->9993/tcp,*:11112->11112/tcp
    d59jgiu9ummi        dcm4chee_ldap                  replicated          1/1                 dcm4che/slapd-dcm4chee:2.6.0-26.0                        *:389->389/tcp
    lxh9h2oaoe9a        dcm4chee_logstash              replicated          1/1                 dcm4che/logstash-dcm4chee:7.17.0-14                      *:8514->8514/udp,*:8514->8514/tcp,*:12201->12201/udp
    o5m1k5jn5od9        dcm4chee_kibana                replicated          1/1                 docker.elastic.co/kibana/kibana:7.17.0                   *:5601->5601/tcp
    vu5ufiv4cixx        dcm4chee_db                    replicated          1/1                 dcm4che/postgres-dcm4chee:14.2-26                        *:5432->5432/tcp
    ```
    
    ```console
    $ docker stack ps dcm4chee
    ID                  NAME                             IMAGE                                                 NODE                DESIRED STATE       CURRENT STATE           ERROR               PORTS
    lq3sahd5akg0        dcm4chee_keycloak-gatekeeper.1   dcm4che/keycloak-gatekeeper:10.0.1                    arc-node            Running             Running 6 minutes ago                       
    6w9sacdo2ik7        dcm4chee_keycloak.1              dcm4che/keycloak:16.1.1                               arc-node            Running             Running 3 minutes ago                       
    wzuwieytbjjt        dcm4chee_ldap.1                  dcm4che/slapd-dcm4chee:2.6.0-26.0                     db-node             Running             Running 3 minutes ago                       
    odxv7xanq173        dcm4chee_logstash.1              dcm4che/logstash-dcm4chee:7.17.0-14                   elk-node            Running             Running 6 minutes ago                       
    x6mphxjcp6fd        dcm4chee_kibana.1                docker.elastic.co/kibana/kibana:7.17.0                elk-node            Running             Running 6 minutes ago                       
    bx5wr396bvhh        dcm4chee_elasticsearch.1         docker.elastic.co/elasticsearch/elasticsearch:7.17.0  elk-node            Running             Running 6 minutes ago                       
    589p3yv4vlus        dcm4chee_arc.1                   dcm4che/dcm4chee-arc-psql:5.26.0-secure               arc-node            Running             Running 4 minutes ago                       
    xeh6u4zg205u        dcm4chee_db.1                    dcm4che/postgres-dcm4chee:14.2-26                     db-node             Running             Running 4 minutes ago                       
    ```

5. ##### Register the Archive UI as OIDC client in Keycloak as described in [above](#register-the-archive-ui-as-oidc-client-in-keycloak).

6. ##### Register the Keycloak Proxy as OIDC client in Keycloak as described [above](#register-the-Keycloak-proxy-as-oidc-client-in-keycloak).

7. ##### (Conditional) Update Keycloak Gatekeeper service with adjusted Client Secret
    If you configured the OCID client for Keycloak Gatekeeper with `Access Type: confidential`, you have to adjust the
    value for the environment variable `PROXY_CLIENT_SECRET` of the `keycloak-gatekeeper` service in
    `docker-compose.yml` to match with the actual value from the `Credentials` tab for the OIDC client in the Realm
    Admin Console of Keycloak and update the Keycloak Gatekeeper service by invoking
    ```console
    $ docker stack deploy -c docker-compose.yml dcm4chee
    Updating service dcm4chee_archive (id: nuudyr5klhsnddgelzswi8v9n)
    Updating service dcm4chee_elasticsearch (id: pzia3mwd7j0yw6ege0rsqztnp)
    Updating service dcm4chee_kibana (id: sa2ora66tyzvpzzfzucc0kwwg)
    Updating service dcm4chee_logstash (id: v90zk4kouotqnxt2o2bpl5hma)
    Updating service dcm4chee_ldap (id: t5e2fe622zvbizfdjy6so3j90)
    Updating service dcm4chee_keycloak (id: s9729xyqozqjrru6qz2izbbfi)
    Updating service dcm4chee_keycloak-gatekeeper (id: 21mgvpigzi51l4w8wwv215yqj)
    Updating service dcm4chee_db (id: 06ug78g6se1mpqpkr28vggtqs)
    ```
    in the directory containing `docker-compose.yml` and `docker-compose.env` again.

8. ##### You may stop services as described [above](#you-may-stop-services-by).

9. ##### You may remove all 8 services from the swarm by
    ```console
    $ docker stack rm dcm4chee
    Removing service dcm4chee_arc
    Removing service dcm4chee_db
    Removing service dcm4chee_kibana
    Removing service dcm4chee_elasticsearch
    Removing service dcm4chee_logstash
    Removing service dcm4chee_keycloak
    Removing service dcm4chee_ldap
    Removing service dcm4chee_keycloak-gatekeeper
    Removing network dcm4chee_default
    ```

10. ##### You may delete the swarm as described [above](#you-may-delete-the-swarm-by).

### Use [Docker swarm UI: Swarmpit](https://raghavendar-d.medium.com/docker-swarm-ui-swarmpit-d53bb21e528)

Installation:
```
$ curl -o swarmpit.yaml https://raw.githubusercontent.com/swarmpit/swarmpit/master/docker-compose.yml
$ docker stack deploy -c swarmpit.yaml swarmpit
```
swarmpit runs on port 888, so open your browser `http://<IP>:888`:
![](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/swarmpit.png)
