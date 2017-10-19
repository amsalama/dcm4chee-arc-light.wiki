###### Archive services for secured UI using [Keycloak](http://www.keycloak.org/) as Authentication Server and storing System and Audit Logs to [Elastic Stack](https://www.elastic.co/products) distributed over 3 nodes

[[/images/distribute-archive-services.png]]

##### Ensure that there is a hostname entry in your DNS server for all 3 Nodes.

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

###### On the Elastic Stack Node

You will probably not be able to create a system group and user matching the elasticsearch user and group of the
Elasticsearch container, because the used (u/g)id: `102` is typically already assigned to another system user/group
on your host:

```console 
$ sudo groupadd -r elasticsearch-dcm4chee --gid=102
groupadd: GID '102' already exists
```

##### [System Configuration for Elasticsearch](https://www.elastic.co/guide/en/elasticsearch/reference/current/system-config.html) on the Elastic Stack Node

- [Disable swapping](https://www.elastic.co/guide/en/elasticsearch/reference/current/setup-configuration-memory.html)

``` 
$ sudo sysctl -w vm.swappiness=1
$ echo 'vm.swappiness=1' >> /etc/sysctl.conf (to persist reboots)
```

- [Ensure sufficient virtual memory for Elasticsearch](https://www.elastic.co/guide/en/elasticsearch/reference/current/vm-max-map-count.html)

``` 
$ sudo sysctl -w vm.max_map_count=262144
$ echo 'vm.max_map_count=262144' >> /etc/sysctl.conf (to persist reboots)
```

Continue using [Docker Command Line](#use-docker-commandline) or [Docker Compose](#use-docker-compose) alternatively:

### [Use Docker Command Line](https://docs.docker.com/engine/reference/commandline/cli/)

#### On the Elastic Stack Node

1. ##### Create an user-defined bridge network

    ```
    $ docker network create dcm4chee_default
    ```

2. ##### Start Elasticsearch as described in [Run all archive services with secured UI and storing System and Audit logs to Elastic Stack on a single host](Run-all-archive-services-with-secured-UI-and-storing-System-and-Audit-logs-to-Elastic-Stack-on-a-single-host#start-elasticsearch)

3. ##### Start Kibana as described in [Run all archive services with secured UI and storing System and Audit logs to Elastic Stack on a single host](Run-all-archive-services-with-secured-UI-and-storing-System-and-Audit-logs-to-Elastic-Stack-on-a-single-host#start-kibana)

4. ##### Start Logstash as described in [Run all archive services with secured UI and storing System and Audit logs to Elastic Stack on a single host](Run-all-archive-services-with-secured-UI-and-storing-System-and-Audit-logs-to-Elastic-Stack-on-a-single-host#start-logstash)

5. ##### Start Keycloak Proxy Server securing Kibana

    Launch a container providing Keycloak Proxy Server securing Kibana into the created network, e.g:
    ```
    $ docker run --network=dcm4chee_default --name keycloak-proxy \
               --log-driver gelf \
               --log-opt gelf-address=udp://<elk-node>:12201 \
               --log-opt tag=keycloak-proxy
               -p 8601:8601 \
               -p 8643:8643 \
               -e HTTP_PORT=8601 \
               -e HTTPS_PORT=8643 \
               -e AUTH_SERVER_URL=https://<arc-node>:8843/auth \
               -v /etc/localtime:/etc/localtime:ro \
               -v /etc/timezone:/etc/timezone:ro \
               -d dcm4che/keycloak-proxy:3.2.1-1
    ```
    which differs from [Run all archive services with secured UI and storing System and Audit logs to Elastic Stack on a single host](Run-all-archive-services-with-secured-UI-and-storing-System-and-Audit-logs-to-Elastic-Stack-on-a-single-host#start-start-keycloak-proxy-server-securing-kibana)
    by 
    - `--log-opt gelf-address=udp://<elk-node>:12201` - you have to replace _\<elk-node>_ by the hostname of the Elastic Stack Node.
    - `-e AUTH_SERVER_URL=https://<arc-node>:8843/auth` - you have to replace _\<arc-node>_ by the hostname of the Archive Node.

#### On the Database Node

1. ##### Create an user-defined bridge network

    ```
    $ docker network create dcm4chee_default
    ```

2. ##### Start OpenLDAP Server

    Launch a container providing the LDAP server into the created network, e.g:
    ```
    $ docker run --network=dcm4chee_default --name ldap \
               --log-driver gelf \
               --log-opt gelf-address=udp://<elk-node>:12201 \
               --log-opt tag=slapd
               -p 389:389 \
               -e SYSLOG_HOST=<elk-node> \
               -e SYSLOG_PORT=8514 \
               -e SYSLOG_PROTOCOL=TLS \
               -v /etc/localtime:/etc/localtime:ro \
               -v /etc/timezone:/etc/timezone:ro \
               -v /var/local/dcm4chee-arc/ldap:/var/lib/ldap \
               -v /var/local/dcm4chee-arc/slapd.d:/etc/ldap/slapd.d \
               -d dcm4che/slapd-dcm4chee:2.4.44-10.6
    ```
    which differs from [Run all archive services with secured UI and storing System and Audit logs to Elastic Stack on a single host](Run-all-archive-services-with-secured-UI-and-storing-System-and-Audit-logs-to-Elastic-Stack-on-a-single-host#start-openldap-server)
    by `--log-opt gelf-address=udp://<elk-node>:12201` and `-e SYSLOG_HOST=<elk-node>` - you have to replace _\<elk-node>_ by the hostname of the Elastic Stack Node.

3. ##### Start PostgreSQL Server

    Launch a container providing the database server into the created network, e.g:
    ```
    $ docker run --network=dcm4chee_default --name db \
               --log-driver gelf \
               --log-opt gelf-address=udp://<elk-node>:12201 \
               --log-opt tag=postgres
               -p 5432:5432 \
               -e POSTGRES_DB=pacsdb \
               -e POSTGRES_USER=pacs \
               -e POSTGRES_PASSWORD=pacs \
               -v /etc/localtime:/etc/localtime:ro \
               -v /etc/timezone:/etc/timezone:ro \
               -v /var/local/dcm4chee-arc/db:/var/lib/postgresql/data \
               -d dcm4che/postgres-dcm4chee:9.6-10
    ```

    which differs from [Run all archive services with secured UI and storing System and Audit logs to Elastic Stack on a single host](Run-all-archive-services-with-secured-UI-and-storing-System-and-Audit-logs-to-Elastic-Stack-on-a-single-host#start-postgresql-server)
    by `--log-opt gelf-address=udp://<elk-node>:12201` - you have to replace _\<elk-node>_ by the hostname of the Elastic Stack Node.

#### On the Archive Node

1. ##### Create an user-defined bridge network

    ```
    $ docker network create dcm4chee_default
    ```

2. ##### Start Keycloak Authentication Server on the Archive Node

    Launch a container providing preconfigured Keycloak Authentication Server into the created network, e.g:
    ```
    $ docker run --network=dcm4chee_default --name keycloak \
               --log-driver gelf \
               --log-opt gelf-address=udp://<elk-node>:12201 \
               --log-opt tag=keycloak
               -p 8880:8880 \
               -p 8843:8843 \
               -p 8990:8990 \
               -e HTTP_PORT=8880 \
               -e HTTPS_PORT=8843 \
               -e MANAGEMENT_HTTP_PORT=8990 \
               -e KEYCLOAK_WAIT_FOR='<db-node>:389 <elk-node>:8514' \
               -v /etc/localtime:/etc/localtime:ro \
               -v /etc/timezone:/etc/timezone:ro \
               -v /var/local/dcm4chee-arc/keycloak:/opt/keycloak/standalone \
               -d dcm4che/keycloak:3.2.1-10.6-logstash
    ```
    which differs from [Run all archive services with secured UI and storing System and Audit logs to Elastic Stack on a single host](Run-all-archive-services-with-secured-UI-and-storing-System-and-Audit-logs-to-Elastic-Stack-on-a-single-host#start-keycloak-authentication-server)
    by `--log-opt gelf-address=udp://<elk-node>:12201` and `-e KEYCLOAK_WAIT_FOR='<db-node>:389 <elk-node>:8514'` -
    you have to replace _\<db-node>_ and _\<elk-node>_ by the hostnames of the Database and the Elastic Stack Node.

3. ##### Start Wildfly with deployed dcm4che Archive 5 application

    Launch a container providing Wildfly with deployed dcm4che Archive 5 application into the created network, e.g:
    ```
    $ docker run --network=dcm4chee_default --name arc \
               --log-driver gelf \
               --log-opt gelf-address=udp://<elk-host>:12201 \
               --log-opt tag=dcm4chee-arc \
               -p 8080:8080 \
               -p 8443:8443 \
               -p 9990:9990 \
               -p 11112:11112 \
               -p 2575:2575 \
               -e POSTGRES_DB=pacsdb \
               -e POSTGRES_USER=pacs \
               -e POSTGRES_PASSWORD=pacs \
               -e WILDFLY_WAIT_FOR='<db-node>:389 <db-node>:5432 <elk-node>:8514' \
               -e AUTH_SERVER_URL=https://<arc-node>:8843/auth \
               -v /etc/localtime:/etc/localtime:ro \
               -v /etc/timezone:/etc/timezone:ro \
               -v /var/local/dcm4chee-arc/wildfly:/opt/wildfly/standalone \
               -d dcm4che/dcm4chee-arc-psql:5.10.6-logstash-secure-ui
    ```
    which differs from [Run all archive services with secured UI and storing System and Audit logs to Elastic Stack on a single host](Run-all-archive-services-with-secured-UI-and-storing-System-and-Audit-logs-to-Elastic-Stack-on-a-single-host#start-wildfly-with-deployed-dcm4che-archive-5-application)
    by
    - `--log-opt gelf-address=udp://<elk-node>:12201`
    - `-e WILDFLY_WAIT_FOR='<db-node>:389 <db-node>:5432 <elk-node>:8514'`
    - `-e AUTH_SERVER_URL=https://<arc-node>:8843/auth`
    (you have to replace _\<arc-node>_, _\<db-node>_ and _\<elk-node>_  by the hostnames of the Archive, Database and Elastic Stack node).

4. ##### Register the Archive UI as OIDC client in Keycloak

    Sign in with User/Password `admin`/`admin` at the Realm Admin Console of Keycloak at
    `https://<arc-node>:8843/auth/admin/dcm4che/console` - you have to replace _\<arc-node>_ by the hostname of
    the Archive Node. If you changed the default realm name: `dcm4che` by environment variable `REALM_NAME` for the
    Keycloak and the Archive Container, you also have to replace `dcm4che` by the that value in the URL.

    [Create an OIDC client](http://www.keycloak.org/docs/3.2/server_admin/topics/clients/client-oidc.html) with 
    `dcm4chee-arc-ui` - or the value you specified as `UI_CLIENT_ID` for the Archive container - as `Client ID`
    and `https://<arc-node>:8443/dcm4chee-arc/ui2` as `Root URL`.

    If you want to be able to access the Archive UI also at `http://<arc-node>:8080/dcm4chee-arc/ui2`, you have to
    add `http://<arc-node>:8080/dcm4chee-arc/ui2/*` as `Valid Redirect URI` in the client `Settings` tab:

    [[/images/keycloak-client-dcm4chee-arc-ui.png]]


5. #### Register the Keyclock Proxy as OIDC client in Keycloak

    Sign in with User/Password `admin`/`admin` at the Realm Admin Console of Keycloak at
    `https://<arc-node>:8843/auth/admin/dcm4che/console` - you have to replace _\<arc-node>_ by the hostname of
    the Archive Node. If you changed the default realm name: `dcm4che` by environment variable `REALM_NAME` for the
    Keycloak, the Keycloak Proxy and the Archive Container, you also have to replace `dcm4che` by the that value in
    the URL.

    [Create an OIDC client](http://www.keycloak.org/docs/3.2/server_admin/topics/clients/client-oidc.html) with 
    `kibana` - or the value you specified as `CLIENT_ID` for the Keycloak Proxy container - as `Client ID`
    and `https://<elk-node>:8643` as `Root URL` - you have to replace _\<elk-node>_ by the hostname of
    the Elastic Stack Node.

    If you want to be able to access Kibana also at `http://<elk-node>:8601`, you have to add
    `http://<elk-node>:8601/*` as `Valid Redirect URI` in the client `Settings` tab:
 
    [[/images/keycloak-client-kibana.png]]


## Use [Docker Compose](https://docs.docker.com/compose)

Alternatively to [Docker Command Line](#use-docker-commandline) one may use
[Docker Compose](https://docs.docker.com/compose/) to take care for starting all 8 containers:

#### On the Elastic Stack Node

1. ##### Specify the services in a configuration file `docker-compose.yml` (e.g.):
    ```yaml
    version: "3"
    services:
      elasticsearch:
        image: elasticsearch:5.5.1
        environment:
          ES_JAVA_OPTS: -Xms512m -Xmx512m
        logging:
          driver: json-file
          options:
            max-size: "10m"
        ports:
          - "9200:9200"
          - "9300:9300"
        volumes:
          - /etc/localtime:/etc/localtime:ro
          - /etc/timezone:/etc/timezone:ro
          - /var/local/dcm4chee-arc/elasticsearch:/usr/share/elasticsearch/data
      kibana:
        image: kibana:5.5.1
        logging:
          driver: json-file
          options:
            max-size: "10m"
        depends_on:
          - elasticsearch
        volumes:
          - /etc/localtime:/etc/localtime:ro
          - /etc/timezone:/etc/timezone:ro
      logstash:
        image: dcm4che/logstash-dcm4chee:5.5.1-4
        logging:
          driver: json-file
          options:
            max-size: "10m"
        ports:
          - "12201:12201/udp"
          - "8514:8514/udp"
          - "8514:8514"
        depends_on:
          - elasticsearch
        volumes:
          - /etc/localtime:/etc/localtime:ro
          - /etc/timezone:/etc/timezone:ro
      keycloak-proxy:
        image: dcm4che/keycloak-proxy:3.2.1-1
        logging:
          driver: gelf
          options:
            gelf-address: "udp://<elk-node>:12201"
            tag: keycloak-proxy
        ports:
          - "8601:8601"
          - "8643:8643"
        env_file: docker-compose.env
        environment:
          HTTP_PORT: 8601
          HTTPS_PORT: 8643
        depends_on:
          - kibana
        volumes:
          - /etc/localtime:/etc/localtime:ro
          - /etc/timezone:/etc/timezone:ro
    ```

2. ##### Specify the environment variables in the referenced file `docker-compose.env` (e.g.):
    ```INI
    SYSLOG_HOST=<elk-node>
    SYSLOG_PORT=8514
    SYSLOG_PROTOCOL=TLS
    STORAGE_DIR=/storage/fs1
    POSTGRES_DB=pacsdb
    POSTGRES_USER=pacs
    POSTGRES_PASSWORD=pacs
    AUTH_SERVER_URL=https://<arc-node>:8843/auth
    ```
    You have to replace _\<arc-node>_ and _\<elk-node>_  by the hostnames of the Archive and Elastic Stack node.

3. ##### Create and start the 4 containers by invoking
    ```console
    $ docker-compose -p dcm4chee up -d
    Creating network "dcm4chee_default" with the default driver
    Starting dcm4chee_elasticsearch_1 ... 
    Starting dcm4chee_elasticsearch_1 ... done
    Creating dcm4chee_logstash_1 ... 
    Creating dcm4chee_kibana_1 ... 
    Creating dcm4chee_logstash_1
    Creating dcm4chee_kibana_1 ... done
    Creating dcm4chee_keycloak-proxy_1 ... 
    Creating dcm4chee_keycloak-proxy_1 ... done
    ```
    in the directory containing `docker-compose.yml` and `docker-compose.env`.

#### On the Database Node

1. ##### Specify the services in a configuration file `docker-compose.yml`:
    ```yaml
    version: "3"
    services:
      ldap:
        image: dcm4che/slapd-dcm4chee:2.4.44-10.6
        logging:
          driver: gelf
          options:
            gelf-address: "udp://<elk-node>:12201"
            tag: slapd
        ports:
          - "389:389"
        env_file: docker-compose.env
        volumes:
          - /etc/localtime:/etc/localtime:ro
          - /etc/timezone:/etc/timezone:ro
          - /var/local/dcm4chee-arc/ldap:/var/lib/ldap
          - /var/local/dcm4chee-arc/slapd.d:/etc/ldap/slapd.d
      db:
        image: dcm4che/postgres-dcm4chee:9.6-10
        logging:
          driver: gelf
          options:
            gelf-address: "udp://<elk-node>:12201"
            tag: postgres
        ports:
          - "5432:5432"
        env_file: docker-compose.env
        volumes:
          - /etc/localtime:/etc/localtime:ro
          - /etc/timezone:/etc/timezone:ro
          - /var/local/dcm4chee-arc/db:/var/lib/postgresql/data
    ```
    You have to replace _\<elk-node>_  by the hostname of theElastic Stack node.

2. ##### Specify the environment variables in the referenced file `docker-compose.env` as [above](#specify-the-environment-variables-in-the-referenced-file-docker-composeenv-eg).

3. ##### Create and start the 8 containers by invoking
    ```console
    $ docker-compose -p dcm4chee up -d
    Creating network "dcm4chee_default" with the default driver
    Creating dcm4chee_db_1 ... 
    Creating dcm4chee_ldap_1 ... 
    Creating dcm4chee_ldap_1
    Creating dcm4chee_db_1 ... done
    ```
    in the directory containing `docker-compose.yml` and `docker-compose.env`.

#### On the Archive Node

1. ##### Specify the services in a configuration file `docker-compose.yml` (e.g.):
    ```yaml
    version: "3"
    services:
      keycloak:
        image: dcm4che/keycloak:3.2.1-10.6-logstash
        logging:
          driver: gelf
          options:
            gelf-address: "udp://<elk-node>:12201"
            tag: keycloak
        ports:
          - "8880:8880"
          - "8843:8843"
          - "8990:8990"
        env_file: docker-compose.env
        environment:
          HTTP_PORT: 8880
          HTTPS_PORT: 8843
          MANAGEMENT_HTTP_PORT: 8990
          KEYCLOAK_WAIT_FOR: <db-node>:389 <elk-node>:8514
        volumes:
          - /etc/localtime:/etc/localtime:ro
          - /etc/timezone:/etc/timezone:ro
          - /var/local/dcm4chee-arc/keycloak:/opt/keycloak/standalone
      arc:
        image: dcm4che/dcm4chee-arc-psql:5.10.6-logstash-secure-ui
        logging:
          driver: gelf
          options:
            gelf-address: "udp://<elk-node>:12201"
            tag: dcm4chee-arc
        ports:
          - "8080:8080"
          - "8443:8443"
          - "9990:9990"
          - "11112:11112"
          - "2575:2575"
        env_file: docker-compose.env
        environment:
          WILDFLY_CHOWN: /opt/wildfly/standalone /storage
          WILDFLY_WAIT_FOR: <db-node>:389 <db-node>:5432 <elk-node>:8514
        depends_on:
          - keycloak
        volumes:
          - /etc/localtime:/etc/localtime:ro
          - /etc/timezone:/etc/timezone:ro
          - /var/local/dcm4chee-arc/wildfly:/opt/wildfly/standalone
          - /var/local/dcm4chee-arc/storage:/storage
    ```
    You have to replace _\<db-node>_ and _\<elk-node>_  by the hostnames of the Database and Elastic Stack node.


2. ##### Specify the environment variables in the referenced file `docker-compose.env` as [above](#specify-the-environment-variables-in-the-referenced-file-docker-composeenv-eg).

3. ##### Create and start the 2 containers by invoking
    ```console
    $ docker-compose -p dcm4chee up -d
    Creating network "dcm4chee_default" with the default driver
    Creating dcm4chee_keycloak_1 ... 
    Creating dcm4chee_keycloak_1 ... done
    Creating dcm4chee_arc_1 ... 
    Creating dcm4chee_arc_1 ... done
    ```
    in the directory containing `docker-compose.yml` and `docker-compose.env`.

4. ##### Register the Archive UI as OIDC client in Keycloak as descripted in [above](#register-the-archive-ui-as-oidc-client-in-keycloak).

5. ##### Register the Keyclock Proxy as OIDC client in Keycloak as descripted [above](#register-the-keyclock-proxy-as-oidc-client-in-keycloak).
