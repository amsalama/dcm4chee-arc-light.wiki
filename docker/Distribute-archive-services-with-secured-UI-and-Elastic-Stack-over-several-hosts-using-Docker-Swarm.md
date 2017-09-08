## Distribute archive services with secured UI and [Elastic Stack](https://www.elastic.co/products) over several hosts using [Docker Swarm](https://docs.docker.com/engine/swarm/)

E.g. Distribute archive services over 3 nodes:

[[images/distribute-archive-services.png]]

1. ##### Ensure that there is a hostname entry in your DNS server for the Archive Node.

2. ##### (Optional) Create system groups and users with particular group and user IDs used by the archive services

    - at the Archive Node, e.g.:
        ```
        $ sudo -i
        # groupadd -r dcm4chee-arc --gid=1023 && useradd -r -g dcm4chee-arc --uid=1023 dcm4chee-arc
        # groupadd -r keycloak-dcm4chee --gid=1029 && useradd -r -g keycloak-dcm4chee --uid=1029 keycloak-dcm4chee
        # exit
        ```
    - at the Database Node, e.g.:
       ```
        $ sudo -i
        # groupadd -r slapd-dcm4chee --gid=1021 && useradd -r -g slapd-dcm4chee --uid=1021 slapd-dcm4chee
        # groupadd -r postgres-dcm4chee --gid=999 && useradd -r -g postgres-dcm4chee --uid=999 postgres-dcm4chee
        # exit
        ```
    - at the Elastic Stack Node:
        You will propably not be able to create a system group and user matching the elasticsearch user and group of the
        Elasticsearch container, because the used (u/g)id: `102` is typically already assigned to another system user/group
        on your host:
    
        ```console 
        $ sudo groupadd -r elasticsearch-dcm4chee --gid=102
        groupadd: GID '102' already exists
        ```

3. ##### Create bind mounted host directories

    - at the Archive Node, e.g.:
        ```
        $ sudo mkdir -p /var/local/dcm4chee-arc/keycloak
        $ sudo mkdir -p /var/local/dcm4chee-arc/wildfly
        $ sudo mkdir -p /var/local/dcm4chee-arc/storage
        ```
    - at the Database Node, e.g.:
        ```
        $ sudo mkdir -p /var/local/dcm4chee-arc/ldap
        $ sudo mkdir -p /var/local/dcm4chee-arc/slapd.d
        $ sudo mkdir -p /var/local/dcm4chee-arc/db
        ```
    - at the Elastic Stack Node:
        ```
        $ sudo mkdir -p /var/local/dcm4chee-arc/elasticsearch
        ```

4. ##### Create a swarm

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

5. ##### Create worker nodes joined to the existing swarm

    On each of the other 2 nodes run the command produced by the `$ docker swarm init` output to
    create a worker node joined to the existing swarm, e.g.:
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
    o5xraaz2lhxe8bhmjt22mzzka *   gunter-nb           Ready               Active              Leader
    rw89dvm047372gswfmzp0v0vh     db-node             Ready               Active              
    ```

6. ##### Create an overlay network

    Create an overlay network on the manager node:
    ```
    $ docker network create --driver overlay dcm4chee_default
    ```

7. ##### Start Elasticsearch

    Create a Swarm Service running Elasticsearch on the Elastic Stack node, e.g:
    ```
    $ docker service create \
               --network dcm4chee_default \
               --name elasticsearch \
               --constraint 'node.hostname == elk-node' \
               -p 9200:9200 \
               -p 9300:9300 \
               --mount type=bind,src=/etc/localtime,dst=/etc/localtime,readonly \
               --mount type=bind,src=/var/local/dcm4chee-arc/elasticsearch,dst=/usr/share/elasticsearch/data \
               -d elasticsearch:5.5.1
    ```

    ```
    -p 9200:9200 \
    -p 9300:9300 \
    ```
    publishes the REST (`9200`) and the node communication (`9300`) port of Elasticsearch to clients outside the swarm.
    It is not required for running the Archive, because the Logstash and the Kibana container connects to Elasticsearch
    over the created overlay network.

    Bind mount `--mount type=bind,src=/etc/localtime,dst=/etc/localtime,readonly` duplicates your host timezone inside
    the container. Otherwise the container timezone is UTC.
    
    Bind mount `--mount type=bind,src=/var/local/dcm4chee-arc/elasticsearch,/usr/share/elasticsearch/data` takes care
    to store the data in the specified host directory. It is initialized on first container start-up if it is not already
    present in the specified host directory. That ensures that the data does not get lost on deletion and re-creation
    of the Elasticsearch container.

8. ##### Start Kibana

    Create a Swarm Service running Kibana on the Elastic Stack node, e.g:
    ```
    $ docker service create \
               --network dcm4chee_default \
               --name kibana \
               --constraint 'node.hostname == elk-node' \
               --mount type=bind,src=/etc/localtime,dst=/etc/localtime,readonly \
               -d kibana:5.5.1
    ```

    You may enable accessing Kibana from any web browser without user authentication publishing the http port of Kibana
    to clients outside the swarm.
    
    Otherwise web browsers have to access Kibana via the Keycloak Proxy which provides the User Authentication against
    Keycloak and which forwards HTTP requests from authorized users to Kibana over the created overlay network.

    Bind mount `--mount type=bind,src=/etc/localtime,dst=/etc/localtime,readonly` duplicates your host timezone inside
    the container. Otherwise the container timezone is UTC.

9. ##### Start Logstash

    Create a Swarm Service running Logstash on the Elastic Stack node, e.g:
    ```
    $ docker service create \
               --network dcm4chee_default \
               --name logstash \
               --constraint 'node.hostname == elk-node' \
               -p 12201:12201/udp \
               -p 8514:8514/udp \
               -p 8514:8514 \
               --mount type=bind,src=/etc/localtime,dst=/etc/localtime,readonly \
               -d dcm4che/logstash-dcm4chee:5.5.1-3
    ```

    ```
    -p 12201:12201/udp \
    -p 8514:8514/udp \
    -p 8514:8514 \
    ```
    publishes the configured GELF Logger (`12201`) and Syslog (`8514`) port of Logstash to clients outside the swarm.
    It is not required for running the Archive, because the containers providing Keycloak, the Keycloak Proxy and the
    Archive application connects to Logstash over the created overlay network.

    Bind mount `--mount type=bind,src=/etc/localtime,dst=/etc/localtime,readonly` duplicates your host timezone inside
    the container. Otherwise the container timezone is UTC.

10. ##### Start OpenLDAP Server

    Create a Swarm Service running the LDAP server on the Database node, e.g:
    ```
    $ docker service create \
               --network dcm4chee_default \
               --name ldap \
               --constraint 'node.hostname == db-node' \
               -p 389:389 \
               -e STORAGE_DIR=/storage/fs1 \
               -e SYSLOG_HOST=logstash \
               -e SYSLOG_PORT=8514 \
               -e SYSLOG_PROTOCOL=TLS \
               --mount type=bind,src=/etc/localtime,dst=/etc/localtime,readonly \
               --mount type=bind,src=/var/local/dcm4chee-arc/ldap,dst=/var/lib/ldap \
               --mount type=bind,src=/var/local/dcm4chee-arc/slapd.d,dst=/var/lib/slapd.d \
               -d dcm4che/slapd-dcm4chee:2.4.44-10.5
    ```

    `-p 389:389` publishes ldap port `389` to LDAP clients outside the swarm. It is not required for running the Archive,
    because the Archive container connects the LDAP port of the LDAP server container over the created overlay network.

    `-e STORAGE_DIR=/storage/fs1` specifies `/storage/fs1` (default: `/opt/wildfly/standalone/data/fs1`) as path of the
    directory - inside of the Archive container - where the Archive stores received DICOM objects.

    ```
    -e SYSLOG_HOST=logstash
    -e SYSLOG_PORT=8514
    -e SYSLOG_PROTOCOL=TLS
    ```
    specifies to emit audit logs to the Logstash container, using TLS (default: UDP).

    Bind mount `--mount type=bind,src=/etc/localtime,dst=/etc/localtime,readonly` duplicates your host timezone inside
    the container. Otherwise the container timezone is UTC.

    Bind mount `--mount type=bind,src=/var/local/dcm4chee-arc/ldap,dst=/var/lib/ldap` and
    `--mount type=bind,src=/var/local/dcm4chee-arc/slapd.d,dst=/var/lib/slapd.d` takes care to store the LDAP database
    and the OpenLDAP server configuration in the specified host directories. They are initialized on first container
    start-up if they are not already present in the specified host directories. That ensures that changes on the
    Archive configuration does not get lost on deletion and re-creation of the OpenLDAP Server container.

11. ##### Start Keycloak Authentication Server

    Create a Swarm Service running preconfigured Keycloak Authentication Server on the Archive node, e.g:
    ```
    $ docker service create \
               --network dcm4chee_default \
               --name keycloak \
               --constraint 'node.hostname == gunter-nb' \
               -p 8880:8880 \
               -p 8843:8843 \
               -p 8990:8990 \
               -e HTTP_PORT=8880 \
               -e HTTPS_PORT=8843 \
               -e MANAGEMENT_HTTP_PORT=8990 \
               -e KEYCLOAK_WAIT_FOR="ldap:389 logstash:8514" \
               --mount type=bind,src=/etc/localtime,dst=/etc/localtime,readonly \
               --mount type=bind,src=/var/local/dcm4chee-arc/keycloak,dst=/opt/keycloak/standalone \
               -d dcm4che/keycloak:3.2.1-1-logstash
    ```

    ```
    -p 8880:8880 \
    -p 8843:8843 \
    -p 8990:8990 \
    ```
    publishes the http (`8880`) and https (`8843`) port of Keycloak and the http port (`8990`) of the
    WildFly Administration Console to http(s) clients outside the swarm.

    That port numbers are set by
    ```
    -e HTTP_PORT=8880 \
    -e HTTPS_PORT=8843 \
    -e MANAGEMENT_HTTP_PORT=8990 \
     ```
    to avoid collisions with the http(s) ports used by Wildfly with the deployed dcm4che Archive 5 application by default.

    If you set the environment variables `LDAP_BASE_DN`, `LDAP_ROOTPASS` for the LDAP service, you have to set
    that environment variables also for the Keycloak service. Otherwise Keycloak will fail to connect to the LDAP
    Server. 

    `-e KEYCLOAK_WAIT_FOR="ldap:389 logstash:8514"` delays the start of Keycloak until OpenLDAP and Logstash are
    listening on the specified port.

    Bind mount `--mount type=bind,src=/etc/localtime,dst=/etc/localtime,readonly` duplicates your host timezone inside
    the container. Otherwise the container timezone is UTC.

    Bind mount `--mount type=bind,src=/var/local/dcm4chee-arc/keycloak,dst=/opt/keycloak/standalone` takes care to
    store the Keycloak server configuration in the specified host directory. It is initialized on first container
    start-up if it is not already present in the specified host directory. That ensures that the data does not get lost
    on deletion and re-creation of the Keycloak Server container.

    For further available environment variables of the Keycloak container see
    https://github.com/dcm4che-dockerfiles/keycloak#environment-variables.

12. ##### Start Keycloak Proxy Server securing Kibana

    Create a Swarm Service running Keycloak Proxy Server securing Kibana on the Elastic Stack node, e.g:
    ```
    $ docker service create \
               --network dcm4chee_default \
               --name keycloak-proxy \
               --constraint 'node.hostname == elk-node' \
               -p 8601:8601 \
               -p 8643:8643 \
               -e HTTP_PORT=8601 \
               -e HTTPS_PORT=8643 \
               -e AUTH_SERVER_URL=https://gunter-nb:8843/auth \
               --mount type=bind,src=/etc/localtime,dst=/etc/localtime,readonly \
               -d dcm4che/keycloak-proxy:3.2.1-1
    ```

    ```
    -p 8601:8601 \
    -p 8643:8643 \
    ```
    publishes the http (`8601`) and https (`8643`) port of the Keycloak Proxy to http(s) clients outside the swarm.

    That port numbers are set by:
    ```
    -e HTTP_PORT=8601 \
    -e HTTPS_PORT=8643 \
     ```
    to avoid collisions with the http(s) ports used by Wildfly with the deployed dcm4che Archive 5 application by default.

    `-e AUTH_SERVER_URL=https://<archive-node>:8843/auth` - you have to replace _<archive-node>_ by the hostname of
    the Archive Node, which must be resolvable by your DNS server - specifies Keycloak to redirect requests from not
    logged in users to Keycloak's Login Page.

    For further available environment variables of the Keycloak Proxy container see
    https://github.com/dcm4che-dockerfiles/keycloak-proxy#environment-variables.

    Bind mount `--mount type=bind,src=/etc/localtime,dst=/etc/localtime,readonly` duplicates your host timezone inside
    the container. Otherwise the container timezone is UTC.

13. ##### Start PostgreSQL Server

    Create a Swarm Service running PostgreSQL on the Database node, e.g:
    ```
    $ docker service create \
               --network dcm4chee_default \
               --name db \
               --constraint 'node.hostname == db-node' \
               -p 5432:5432 \
               -e POSTGRES_DB=pacsdb \
               -e POSTGRES_USER=pacs \
               -e POSTGRES_PASSWORD=pacs \
               --mount type=bind,src=/etc/localtime,dst=/etc/localtime,readonly \
               --mount type=bind,src=/var/local/dcm4chee-arc/db,dst=/var/lib/postgresql/data \
               -d dcm4che/postgres-dcm4chee:9.6-10
    ```

    `-p 5432:5432` publishes the PostgreSQL Server port to PostgreSQL clients outside the swarm. It is not required for
    running the Archive, because the Archive container connects the Server port of the PostgreSQL Server container over
    the created overlay network.
    
    ```
    -e POSTGRES_DB=pacsdb \
    -e POSTGRES_USER=pacs \
    -e POSTGRES_PASSWORD=pacs \
    ```
    set the name of the database, a user and its password.
    
    For further available environment variables of the PostgreSQL container see
    https://github.com/dcm4che-dockerfiles/postgres-dcm4chee#environment-variables.

    Bind mount `--mount type=bind,src=/etc/localtime,dst=/etc/localtime,readonly` duplicates your host timezone inside
    the container. Otherwise the container timezone is UTC.
    
    Bind mount `--mount type=bind,src=/var/local/dcm4chee-arc/db,dst=/var/lib/postgresql/data` takes care to store the
    database in the specified host directory. It is initialized on first container start-up if it is not already
    present in the specified host directory. That ensures that the data does not get lost on deletion and re-creation
    of the PostgreSQL Server container.

14. ##### Start Wildfly with deployed dcm4che Archive 5

    Create a Swarm Service running Wildfly with deployed dcm4che Archive 5 application on the Archive node, e.g:
    ```
    $ docker service create \
               --network dcm4chee_default \
               --name arc \
               --constraint 'node.hostname == gunter-nb' \
               -p 8080:8080 \
               -p 8443:8443 \
               -p 9990:9990 \
               -p 11112:11112 \
               -p 2575:2575 \
               -e POSTGRES_DB=pacsdb \
               -e POSTGRES_USER=pacs \
               -e POSTGRES_PASSWORD=pacs \
               -e WILDFLY_WAIT_FOR='ldap:389 db:5432 logstash:8514' \
               -e WILDFLY_CHOWN='/opt/wildfly/standalone /storage' \
               -e AUTH_SERVER_URL=https://gunter-nb:8843/auth \
               --mount type=bind,src=/etc/localtime,dst=/etc/localtime,readonly \
               --mount tye=bind,src=/var/local/dcm4chee-arc/wildfly,dst=/opt/wildfly/standalone \
               --mount type=bind,src=/var/local/dcm4chee-arc/storage,dst=/storage \
               -d dcm4che/dcm4chee-arc-psql:5.10.5-logstash-secure-ui
    ```

    ```
    -p 8080:8080 \
    -p 8443:8443 \
    -p 9990:9990 \
    -p 11112:11112 \
    -p 2575:2575 \
    ```
    publishes the http (`8080`) and https (`8443`) port of the web server and the http port (`9990`) of the
    WildFly Administration Console, and the DICOM (`11112`) and HL7 (`2575`) port of the Archive application to
    http(s) clients, DICOM applications and HL7 senders outside the swarm..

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
    Archive container has write access to the Wildfly configuration and the Archive Storage directory
    - specified by `-e STORAGE_DIR=/storage/fs1` of the LDAP container.    

    `-e AUTH_SERVER_URL=https://<archive-node>:8843/auth` - you have to replace _<archive-node>_ by the hostname of
    the Archive Node, which must be resolvable by your DNS server - specifies Keycloak to redirect requests from not
    logged in users to Keycloak's Login Page.

    If you set the environment variables `REALM_NAME` or `SSL_REQUIRED` for the Keycloak server container, you have to
    set that environment variables also for the Archive container. Otherwise the background out of band REST invocation
    to Keycloak for user authorization will fail.

    If you want to run more than one Archive container, you have to specify different values for environment variable
    `UI_CLIENT_ID` (default: `dcm4chee-arc-ui`), and register each of the Archive UIs in Keycloak.

    For further available environment variables of the Archive container see
    https://github.com/dcm4che-dockerfiles/dcm4chee-arc-psql#environment-variables.

    Bind mount `--mount type=bind,src=/etc/localtime,dst=/etc/localtime,readonly` duplicates your host timezone inside
    the container. Otherwise the container timezone is UTC.

    Bind mount `--mount type=bind,src=/var/local/dcm4chee-arc/wildfly,dst=/opt/wildfly/standalone` takes care to store
    the Wildfly server configuration in the specified host directory. It is initialized on first container start-up if
    it is not already present in the specified host directory. That ensures that the data does not get lost on deletion
    and re-creation of the Archive Server container.

    Bind mount `--mount type=bind,src=/var/local/dcm4chee-arc/storage,dst=/storage` takes care that received
    DICOM objects are actually stored in the specified host directory to ensure that the stored DICOM objects
    does not get lost on deletion and re-creation of the Archive Server container.

15. ##### Register the Archive UI as OIDC client in Keycloak as descripted in [Run all archive services with secured UI on a single host](Run-all-archive-services-with-secured-UI-on-a-single-host#register-the-archive-ui-as-oidc-client-in-keycloak)

16. ##### Register the Keyclock Proxy as OIDC client in Keycloak as descripted in [Run all archive services with secured UI and storing System and Audit logs to Elastic Stack on a single host](Run-all-archive-services-with-secured-UI-and-storing-System-and-Audit-logs-to-Elastic-Stack-on-a-single-host.md#register-the-keyclock-proxy-as-oidc-client-in-keycloak)

17. ##### (Optional) Send CT images to the Archive using [dcm4che/dcm4che-tools](https://github.com/dcm4che-dockerfiles/dcm4che-tools) as descripted in [Run minimum set of archive services on a single host](Run-minimum-set-of-archive-services-on-a-single-host#optional-send-ct-images-to-the-archive-using-dcm4chedcm4che-tools).

18. ##### List services by:

    ```console
    $ docker service ls
    ID                  NAME                MODE                REPLICAS            IMAGE                                                 PORTS
    26xg4sn0vb0q        arc                 replicated          1/1                 dcm4che/dcm4chee-arc-psql:5.10.5-logstash-secure-ui   *:8080->8080/tcp,*:8443->8443/tcp,*:9990->9990/tcp,*:11112->11112/tcp,*:2575->2575/tcp
    dtksw5sv18xt        keycloak            replicated          1/1                 dcm4che/keycloak:3.2.1-1-logstash                     *:8880->8880/tcp,*:8843->8843/tcp,*:8990->8990/tcp
    jt50ort8c7qw        ldap                replicated          1/1                 dcm4che/slapd-dcm4chee:2.4.44-10.5                    *:389->389/tcp
    ku6wx87ap9y9        keycloak-proxy      replicated          1/1                 dcm4che/keycloak-proxy:3.2.1-1                        *:8601->8601/tcp,*:8643->8643/tcp
    pkkqh4zvvop0        logstash            replicated          1/1                 dcm4che/logstash-dcm4chee:5.5.1-3                     *:12201->12201/udp,*:8514->8514/udp,*:8514->8514/tcp
    rn7n79g36u30        db                  replicated          1/1                 dcm4che/postgres-dcm4chee:9.6-10                      *:5432->5432/tcp
    v991z4viy2cn        elasticsearch       replicated          1/1                 elasticsearch:5.5.1                                   *:9200->9200/tcp,*:9300->9300/tcp
    xubeh4sbhm8n        kibana              replicated          1/1                 kibana:5.5.1  
    ```

    ```console
    $ docker service ps elasticsearch kibana logstash ldap keycloak keycloak-proxy db arc
    ID                  NAME                  IMAGE                                                 NODE                DESIRED STATE       CURRENT STATE                   ERROR                       PORTS
    76janjrnoca8        elasticsearch.1       elasticsearch:5.5.1                                   elk-node            Running             Running 4 minutes ago                                
    nqfj2jw1zosw        arc.1                 dcm4che/dcm4chee-arc-psql:5.10.5-logstash-secure-ui   gunter-nb           Running             Running 4 minutes ago                                       
    9w2osm5k7dqy        db.1                  dcm4che/postgres-dcm4chee:9.6-10                      db-node             Running             Running about a minute ago                                  
    829g3b2jtm5m        keycloak-proxy.1      dcm4che/keycloak-proxy:3.2.1-1                        elk-node            Running             Running about a minute ago                                  
    117jw1w92pjr        keycloak.1            dcm4che/keycloak:3.2.1-1-logstash                     gunter-nb           Running             Running 4 minutes ago                                       
    x0f08a5i4x4q        ldap.1                dcm4che/slapd-dcm4chee:2.4.44-10.5                    db-node             Running             Running about a minute ago                                  
    mxbin0wv2h7s        logstash.1            dcm4che/logstash-dcm4chee:5.5.1-3                     elk-node            Running             Running about a minute ago                                  
    qfj2x7ny6p0d        kibana.1              kibana:5.5.1                                          elk-node            Running             Running about a minute ago                                  
    ```

18. ##### Stop services by:

    ```console
    $ docker service scale elasticsearch=0 kibana=0 logstash=0 ldap=0 keycloak=0 keycloak-proxy=0 db=0 arc=0
    elasticsearch scaled to 0
    kibana scaled to 0
    logstash scaled to 0
    ldap scaled to 0
    keycloak scaled to 0
    keycloak-proxy scaled to 0
    db scaled to 0
    arc scaled to 0
    ```

    and start services again by:

    ```console
    $ docker service scale elasticsearch=1 kibana=1 logstash=1 ldap=1 keycloak=1 keycloak-proxy=1 db=1 arc=1
    elasticsearch scaled to 1
    kibana scaled to 1
    logstash scaled to 1
    ldap scaled to 1
    keycloak scaled to 1
    keycloak-proxy scaled to 1
    db scaled to 1
    ```

19. ##### Delete services by
    ```
    $ docker service rm elasticsearch kibana logstash ldap keycloak keycloak-proxy db arc
    ```

    You may delete the created overlay network by
    ```
    $ docker network rm dcm4chee_default
    ```

20. #### Shutdown the swarm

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
 



