###### Secured archive services using [Keycloak](http://www.keycloak.org/) as Authentication Server and storing System and Audit Logs to [Elastic Stack](https://www.elastic.co/products) distributed over 3 nodes

![](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/uml/distribute-archive-services.svg)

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

##### Ensure that Logstash has write access to the file used to persist the fingerprint of the last audit message

You have to mount the file or parent directory specified by environment variable [HASH_FILE](https://github.com/dcm4che-dockerfiles/logstash-dcm4chee#hashtree_file)
to a volume or host directory to avoid to start a new hash tree on every re-creation of the container. The file
(or parent directory) must be writable by the logstash user of the container (uid=1000). E.g., for mapping the file:
```
$ sudo mkdir -p /var/local/dcm4chee-arc/logstash
$ sudo touch /var/local/dcm4chee-arc/logstash/filter-hashtree
$ sudo chown 1000:1000 /var/local/dcm4chee-arc/logstash/filter-hashtree
```
or for mapping the parent directory
```
$ sudo mkdir -p /var/local/dcm4chee-arc/logstash
$ sudo chown 1000:1000 /var/local/dcm4chee-arc/logstash  
```

Continue using [Docker Command Line](#use-docker-command-line) or [Docker Compose](#use-docker-compose) alternatively:

### [Use Docker Command Line](https://docs.docker.com/engine/reference/commandline/cli/)

#### On the Elastic Stack Node

1. ##### Create an user-defined bridge network

    ```
    $ docker network create dcm4chee_default
    ```

2. ##### Start Elasticsearch as described in [Run secured archive services and Elastic Stack on a single host](Run-secured-archive-services-and-Elastic-Stack-on-a-single-host#start-elasticsearch)

3. ##### Start Kibana as described in [Run secured archive services and Elastic Stack on a single host](Run-secured-archive-services-and-Elastic-Stack-on-a-single-host#start-kibana)

4. ##### Start Logstash as described in [Run secured archive services and Elastic Stack on a single host](Run-secured-archive-services-and-Elastic-Stack-on-a-single-host#start-logstash)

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
               -e ARCHIVE_HOST=<arc-host> \
               -e SYSLOG_HOST=<elk-node> \
               -e SYSLOG_PORT=8514 \
               -e SYSLOG_PROTOCOL=TLS \
               -v /var/local/dcm4chee-arc/ldap:/var/lib/openldap/openldap-data \
               -v /var/local/dcm4chee-arc/slapd.d:/etc/openldap/slapd.d \
               -d dcm4che/slapd-dcm4chee:2.6.0-26.0
    ```
    which differs from [Run secured archive services and Elastic Stack on a single host](Run-secured-archive-services-and-Elastic-Stack-on-a-single-host#start-openldap-server)
    by `--log-opt gelf-address=udp://<elk-node>:12201` and `-e SYSLOG_HOST=<elk-node>` - you have to replace
    _\<arc-node>_and _\<elk-node>_ by the hostnames of the Archive and the Elastic Stack Node.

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
               -d dcm4che/postgres-dcm4chee:14.2-26
    ```

    which differs from [Run secured archive services and Elastic Stack on a single host](Run-secured-archive-services-and-Elastic-Stack-on-a-single-host#start-postgresql-server)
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
               -p 8993:8993 \
               -e HTTP_PORT=8880 \
               -e HTTPS_PORT=8843 \
               -e MANAGEMENT_HTTP_PORT=8990 \
               -e MANAGEMENT_HTTPS_PORT=8993 \
               -e LOGSTASH_HOST=<elk-node> \
               -e KEYCLOAK_WAIT_FOR='<db-node>:389 <elk-node>:8514' \
               -v /etc/localtime:/etc/localtime:ro \
               -v /etc/timezone:/etc/timezone:ro \
               -v /var/local/dcm4chee-arc/keycloak:/opt/keycloak/standalone \
               -d dcm4che/keycloak:16.1.1
    ```
    which differs from [Run secured archive services and Elastic Stack on a single host](Run-secured-archive-services-and-Elastic-Stack-on-a-single-host#start-keycloak-authentication-server)
    by
    - `--log-opt gelf-address=udp://<elk-node>:12201`
    - `-e LOGSTASH_HOST=<elk-node>`
    - `-e KEYCLOAK_WAIT_FOR='<db-node>:389 <elk-node>:8514'`
    (you have to replace _\<db-node>_ and _\<elk-node>_ by the hostnames of the Database and the Elastic Stack Node.)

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
               -p 9993:9993 \
               -p 11112:11112 \
               -p 2762:2762 \
               -p 2575:2575 \
               -p 12575:12575 \
               -e POSTGRES_DB=pacsdb \
               -e POSTGRES_USER=pacs \
               -e POSTGRES_PASSWORD=pacs \
               -e LOGSTASH_HOST=<elk-node> \
               -e WILDFLY_WAIT_FOR='<db-node>:389 <db-node>:5432 <elk-node>:8514' \
               -e AUTH_SERVER_URL=https://<arc-node>:8843/auth \
               -v /etc/localtime:/etc/localtime:ro \
               -v /etc/timezone:/etc/timezone:ro \
               -v /var/local/dcm4chee-arc/wildfly:/opt/wildfly/standalone \
               -d dcm4che/dcm4chee-arc-psql:5.26.0-secure
    ```
    which differs from [Run secured archive services and Elastic Stack on a single host](Run-secured-archive-services-and-Elastic-Stack-on-a-single-host#start-wildfly-with-deployed-dcm4che-archive-5-application)
    by
    - `--log-opt gelf-address=udp://<elk-node>:12201`
    - `-e LOGSTASH_HOST=<elk-node>`
    - `-e WILDFLY_WAIT_FOR='<db-node>:389 <db-node>:5432 <elk-node>:8514'`
    - `-e AUTH_SERVER_URL=https://<arc-node>:8843/auth`
    (you have to replace _\<arc-node>_, _\<db-node>_ and _\<elk-node>_  by the hostnames of the Archive, Database and Elastic Stack node).

4. ##### Register the Archive UI as OIDC client in Keycloak

    Sign in with User/Password `root`/`changeit` at the Realm Admin Console of Keycloak at
    `https://<arc-node>:8843/auth/admin/dcm4che/console` - you have to replace _\<arc-node>_ by the hostname of
    the Archive Node. If you changed the default realm name: `dcm4che` by environment variable `REALM_NAME` for the
    Keycloak and the Archive Container, you also have to replace `dcm4che` by the that value in the URL.

    [Create an OIDC client](http://www.keycloak.org/docs/latest/server_admin/index.html#oidc-clients) with 
    `dcm4chee-arc-ui` - or the value you specified as `UI_CLIENT_ID` for the Archive container - as `Client ID`
    and `https://<arc-node>:8443/dcm4chee-arc/ui2` as `Root URL`.

    If you want to be able to access the Archive UI also at `http://<arc-node>:8080/dcm4chee-arc/ui2`, you have to
    add `http://<arc-node>:8080/dcm4chee-arc/ui2/*` as `Valid Redirect URI` and `http://<arc-node>:8080` as
    `Web Origin` in the client `Settings` tab:

    ![](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/keycloak-client-dcm4chee-arc-ui.png)


5. ##### Register the WildFly Administration Console as OIDC client in Keycloak

    Access to the [Wildfly Adminstration Console is also protected with Keycloak](https://docs.jboss.org/author/display/WFLY/Protecting+Wildfly+Adminstration+Console+With+Keycloak).

    You have to create another OIDC client with `wildfly-console` - or the value you specified as `WILDFLY_CONSOLE` for
    the Archive container - as `Client ID` and `https://<arc-node>:9993/console` as `Root URL`.

    Because requests to the http (`9990`) port of the Wildfly Adminstration Console are redirected to the https (`9993`)
    port, there is **no** need to add also `http://<arc-node>:9993/console` as `Valid Redirect URI` in the client
    `Settings` tab.

    Only users with role `ADMINISTRATOR` are permitted to access the WildFly Administration Console.

    Sign out, before verifying that accessing the WildFly Administration Console at `http://<arc-node>:9990` or
    `https://<arc-node>:9993` will redirect you to the Log in page of Keycloak. You may sign in with User/Password
    `root`/`changeit`.

6. ##### Register Keyclock Gatekeeper as OIDC client in Keycloak

    Sign in with User/Password `root`/`changeit` at the Realm Admin Console of Keycloak at
    `https://<arc-node>:8843/auth/admin/dcm4che/console` - you have to replace _\<docker-host>_ by the hostname of
    the docker host. If you changed the default realm name: `dcm4che` by environment variable `REALM_NAME` for the
    Keycloak, the Keycloak Proxy and the Archive Container, you also have to replace `dcm4che` by the that value in
    the URL.

    [Create an OIDC client](http://www.keycloak.org/docs/latest/server_admin/index.html#oidc-clients) with (e.g.)
    `kibana` as `Client ID` and `https://<elk-node>:8643` as `Root URL`. You may change the `Access Type` to
    `confidential` in the client `Settings` tab:

    ![](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/keycloak-client-kibana.png)

    and -  after saving by clicking the `Save` button - switch to the turning up `Credentials` tab and copy the
    `Secret` to for passing it as environment variable `PROXY_CLIENT_SECRET` to Keycloak Gatekeeper container as
    described [above](#start-keycloak-gatekeeper-securing-kibana).
    
    As workaround for a [known issue in current Authentication Server](https://www.keycloak.org/docs/12.0/securing_apps/index.html#known-issues)
    you also have to switch to the `Mappers` tab to create a `Protocol Mapper` with `Audience` as `Mapper Type`
    and the used `Client ID` (e.g.: `kibana`) as `Included Client Audience` with any (e.g.: `audience`) `Name`:

    ![](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/keycloak-client-kibana-mapper.png).

7. ##### Start Keycloak Gatekeeper securing Kibana

    If you configured the OCID client for Keyclock Gatekeeper with `Access Type: confidential`, you have to adjust the
    value of environment variable `PROXY_CLIENT_SECRET` to match the actual value from the `Credentials` tab for the
    OIDC client in the Realm Admin Console of Keycloak.
 
    Launch a container providing Keycloak Gatekeeper securing Kibana into the created network, e.g:
    ```
    $ docker run --network=dcm4chee_default --name keycloak-gatekeeper \
               --log-driver gelf \
               --log-opt gelf-address=udp://<elk-node>:12201 \
               --log-opt tag=keycloak-gatekeaper \
               -p 8643:8643 \
               -e PROXY_LISTEN=:8643
               -e PROXY_REDIRECTION_URL=https://<arc-node>:8643
               -e PROXY_UPSTREAM_URL=http://<elk-node>:5601
               -e PROXY_DISCOVERY_URL=https://<arc-node>:8843/auth/realms/dcm4che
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
    which differs from [Run secured archive services and Elastic Stack on a single host](Run-secured-archive-services-and-Elastic-Stack-on-a-single-host#start-start-keycloak-gatekeeper-securing-kibana)
    by 
    - `--log-opt gelf-address=udp://<elk-node>:12201`, `-e PROXY_UPSTREAM_URL=http://<elk-node>:5601` - you have to
      replace _\<elk-node>_ by the hostname of the Elastic Stack Node.
    - `-e PROXY_REDIRECTION_URL=https://<arc-node>:8643`, `-e PROXY_DISCOVERY_URL=https://<arc-node>:8843/auth/realms/dcm4che`
      you have to replace _\<arc-node>_ by the hostname of the Archive Node.


## Use [Docker Compose](https://docs.docker.com/compose)

Alternatively to [Docker Command Line](#use-docker-command-line) one may use
[Docker Compose](https://docs.docker.com/compose/) to take care for starting all 8 containers:

#### On the Elastic Stack Node

1. ##### Specify the services in a configuration file `docker-compose.yml` (e.g.):
    ```yaml
    version: "3"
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
          - "9200:9200"
          - "9300:9300"
        volumes:
          - /etc/localtime:/etc/localtime:ro
          - /etc/timezone:/etc/timezone:ro
          - /var/local/dcm4chee-arc/elasticsearch:/usr/share/elasticsearch/data
      kibana:
        image: docker.elastic.co/kibana/kibana:7.17.0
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
        image: dcm4che/logstash-dcm4chee:7.17.0-14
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
          - /var/local/dcm4chee-arc/logstash/filter-hashtree:/usr/share/logstash/data/filter-hashtree
     ```

2. ##### Specify the environment variables in the referenced file `docker-compose.env` (e.g.):
    ```INI
    ARCHIVE_HOST=<arc-node>
    SYSLOG_HOST=<elk-node>
    SYSLOG_PORT=8514
    SYSLOG_PROTOCOL=TLS
    STORAGE_DIR=/storage/fs1
    POSTGRES_DB=pacsdb
    POSTGRES_USER=pacs
    POSTGRES_PASSWORD=pacs
    ```
    You have to replace _\<arc-node>_ and _\<elk-node>_  by the hostnames of the Archive and Elastic Stack node.

3. ##### Create and start the 4 containers by invoking
    ```console
    $ docker-compose -p dcm4chee up -d logstash kibana
    Creating network "dcm4chee_default" with the default driver
    Creating dcm4chee_elasticsearch_1 ... done
    Creating dcm4chee_logstash_1 ... done
    Creating dcm4chee_kibana_1 ... done
    ```
    in the directory containing `docker-compose.yml` and `docker-compose.env`.

#### On the Database Node

1. ##### Specify the services in a configuration file `docker-compose.yml`:
    ```yaml
    version: "3"
    services:
      ldap:
        image: dcm4che/slapd-dcm4chee:2.6.0-26.0
        logging:
          driver: gelf
          options:
            gelf-address: "udp://<elk-node>:12201"
            tag: slapd
        ports:
          - "389:389"
        env_file: docker-compose.env
        volumes:
          - /var/local/dcm4chee-arc/ldap:/var/lib/openldap/openldap-data
          - /var/local/dcm4chee-arc/slapd.d:/etc/openldap/slapd.d
      db:
        image: dcm4che/postgres-dcm4chee:14.2-26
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

3. ##### Create and start the 2 containers by invoking
    ```console
    $ docker-compose -p dcm4chee up -d
    Creating network "dcm4chee_default" with the default driver
    Creating dcm4chee_ldap_1 ... done 
    Creating dcm4chee_db_1 ... done
    ```
    in the directory containing `docker-compose.yml` and `docker-compose.env`.

#### On the Archive Node

1. ##### Specify the services in a configuration file `docker-compose.yml` (e.g.):
    ```yaml
    version: "3"
    services:
      keycloak:
        image: dcm4che/keycloak:16.1.1
        logging:
          driver: gelf
          options:
            gelf-address: "udp://<elk-node>:12201"
            tag: keycloak
        ports:
          - "8880:8880"
          - "8843:8843"
          - "8990:8990"
          - "8993:8993"
        env_file: docker-compose.env
        environment:
          HTTP_PORT: 8880
          HTTPS_PORT: 8843
          MANAGEMENT_HTTP_PORT: 8990
          MANAGEMENT_HTTP_PORTS: 8993
          KEYCLOAK_WAIT_FOR: <db-node>:389 <elk-node>:8514
        volumes:
          - /etc/localtime:/etc/localtime:ro
          - /etc/timezone:/etc/timezone:ro
          - /var/local/dcm4chee-arc/keycloak:/opt/keycloak/standalone
      arc:
        image: dcm4che/dcm4chee-arc-psql:5.26.0-secure
        logging:
          driver: gelf
          options:
            gelf-address: "udp://<elk-node>:12201"
            tag: dcm4chee-arc
        ports:
          - "8080:8080"
          - "8443:8443"
          - "9990:9990"
          - "9993:9993"
          - "11112:11112"
          - "2762:2762"
          - "2575:2575"
          - "12575:12575"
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
      keycloak-gatekeeper:
        image: dcm4che/keycloak-gatekeeper:10.0.1
        logging:
          driver: gelf
          options:
            gelf-address: "udp://<elk-node>:12201"
            tag: keycloak-gatekeeper
        ports:
          - "8643:8643"
        environment:
          PROXY_LISTEN: :8643
          PROXY_REDIRECTION_URL: https://<arc-node>:8643
          PROXY_UPSTREAM_URL: http://<elk-node>:5601
          PROXY_DISCOVERY_URL: https://<arc-node>:8843/auth/realms/dcm4che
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
        depends_on:
          - keycloak
    ```
    You have to replace _\<arc-node>_, _\<db-node>_ and _\<elk-node>_  by the hostnames of the Archive, Database and Elastic Stack node.


2. ##### Specify the environment variables in the referenced file `docker-compose.env`, e.g:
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
    you have to replace _\<arc-node>_ and _\<elk-node>_ by the hostnames of the Archive and Elastic Stack node, which
    must be resolvable by your DNS server.

3. ##### Create and start the 2 containers by invoking
    ```console
    $ docker-compose -p dcm4chee up -d
    Creating network "dcm4chee_default" with the default driver
    Creating dcm4chee_keycloak_1 ... done
    Creating dcm4chee_arc_1 ... done
    Creating dcm4chee_keycloak-gatekeeper_1 ... done
    ```
    in the directory containing `docker-compose.yml` and `docker-compose.env`.

4. ##### Register the Archive UI as OIDC client in Keycloak as described in [above](#register-the-archive-ui-as-oidc-client-in-keycloak).

5. ##### Register the WildFly Administration Console as OIDC client in Keycloak as described [above](#register-the-wildfly-adminstration-console-as-oidc-client-in-keycloak).

6. ##### Register Keyclock Gatekeeper as OIDC client in Keycloak as described [above](#register-the-keyclock-gatekeeper-as-oidc-client-in-keycloak)

7. ##### (Conditional) Recreate and start the container running Keyclock Gatekeeper with adjusted Client Secret
    If you configured the OCID client for Keyclock Gatekeeper with `Access Type: confidential`, you have to adjust the
    value for the environment variable `PROXY_CLIENT_SECRET` of the `keycloak-gatekeeper` service in
    `docker-compose.yml` to match with the actual value from the `Credentials` tab for the OIDC client in the Realm
    Admin Console of Keycloak and recreate and restart the Keyclock Gatekeeper container by invoking
    ```console
    $ docker-compose -p dcm4chee up -d
    dcm4chee_keycloak_1 is up-to-date
    dcm4chee_arc_1 is up-to-date
    Recreating dcm4chee_keycloak-gatekeeper_1 ... 
    Recreating dcm4chee_keycloak-gatekeeper_1 ... done
    ```
    in the directory containing `docker-compose.yml` and `docker-compose.env`.
