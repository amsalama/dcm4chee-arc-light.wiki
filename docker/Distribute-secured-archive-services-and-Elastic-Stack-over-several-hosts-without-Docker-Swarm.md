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
               -d dcm4che/slapd-dcm4chee:2.6.2-26.1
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
               --log-opt tag=keycloak \
               -p 8843:8843 \
               -e KC_HTTPS_PORT=8843 \
               -e KC_HOSTNAME=<arc-node> \
               -e KEYCLOAK_ADMIN=admin \
               -e KEYCLOAK_ADMIN_PASSWORD=changeit \
               -e KC_LOG=file \
               -e KC_SPI_LOGIN_PROTOCOL_OPENID_CONNECT_LEGACY_LOGOUT_REDIRECT_URI=true \
               -e ARCHIVE_HOST=<arc-node> \
               -e GELF_ENABLED=true \
               -e LOGSTASH_HOST=<elk-node> \
               -e KIBANA_ROOT_URL=https://<elk-node>:8643 \
               -e KEYCLOAK_WAIT_FOR="<db-node>:389 <elk-node>:8514" \
               -v /etc/localtime:/etc/localtime:ro \
               -v /etc/timezone:/etc/timezone:ro \
               -v /var/local/dcm4chee-arc/keycloak:/opt/keycloak/data \
               -d dcm4che/keycloak:18.0.0
    ```
    which differs from [Run secured archive services and Elastic Stack on a single host](Run-secured-archive-services-and-Elastic-Stack-on-a-single-host#start-keycloak-authentication-server)
    by
    - `--log-opt gelf-address=udp://<elk-node>:12201`
    - `-e KC_HOSTNAME=<arc-node>`
    - `-e ARCHIVE_HOST=<arc-node>`
    - `-e GELF_ENABLED=true`
    - `-e LOGSTASH_HOST=<elk-node>`
    - `-e KIBANA_ROOT_URL=https://<elk-node>:8643`
    - `-e KEYCLOAK_WAIT_FOR='<db-node>:389 <elk-node>:8514'`
      (you have to replace _\<arc-node>_, _\<db-node>_ and _\<elk-node>_  by the hostnames of the Archive, Database and Elastic Stack node).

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
               -e AUTH_SERVER_URL=https://<arc-node>:8843 \
               -v /etc/localtime:/etc/localtime:ro \
               -v /etc/timezone:/etc/timezone:ro \
               -v /var/local/dcm4chee-arc/wildfly:/opt/wildfly/standalone \
               -d dcm4che/dcm4chee-arc-psql:5.26.1-secure
    ```
    which differs from [Run secured archive services and Elastic Stack on a single host](Run-secured-archive-services-and-Elastic-Stack-on-a-single-host#start-wildfly-with-deployed-dcm4che-archive-5-application)
    by
    - `--log-opt gelf-address=udp://<elk-node>:12201`
    - `-e LOGSTASH_HOST=<elk-node>`
    - `-e WILDFLY_WAIT_FOR='<db-node>:389 <db-node>:5432 <elk-node>:8514'`
    - `-e AUTH_SERVER_URL=https://<arc-node>:8843`
    (you have to replace _\<arc-node>_, _\<db-node>_ and _\<elk-node>_  by the hostnames of the Archive, Database and Elastic Stack node).

4. ##### Verify OIDC client for Archive UI in Keycloak

    Sign in with User/Password `root`/`changeit` at the Realm Admin Console of Keycloak at
    `https://<arc-node>:8843/admin/dcm4che/console` - you have to replace _\<arc-node>_ by the hostname of
    the Archive Node. If you changed the default realm name: `dcm4che` by environment variable `REALM_NAME` for the
    Keycloak and the Archive Container, you also have to replace `dcm4che` by the that value in the URL.

    Keycloak docker image `dcm4che/keycloak:18.0.0` and newer creates an OIDC client for the Archive UI on first
    startup, customizable by [environment variables](https://github.com/dcm4che-dockerfiles/keycloak-quarkus#environment-variables)
    [`UI_CLIENT_ID`](https://github.com/dcm4che-dockerfiles/keycloak-quarkus#ui_client_id),
    [`ARCHIVE_HOST`](https://github.com/dcm4che-dockerfiles/keycloak-quarkus#archive_host),
    [`ARCHIVE_HTTP_PORT`](https://github.com/dcm4che-dockerfiles/keycloak-quarkus#archive_http_port) and
    [`ARCHIVE_HTTPS_PORT`](https://github.com/dcm4che-dockerfiles/keycloak-quarkus#archive_https_port):

    ![](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/keycloak-client-dcm4chee-arc-ui.png)


5. ##### Verify OIDC client for Wildfly Administration Console in Keycloak

    Access to the [Wildfly Administration Console is also protected with Keycloak](https://docs.jboss.org/author/display/WFLY/Protecting%20Wildfly%20Adminstration%20Console%20With%20Keycloak.html).

    Keycloak docker image `dcm4che/keycloak:18.0.0` and newer creates also another OIDC client for the Wildfly Administration
    Console on first startup, customizable by [environment variables](https://github.com/dcm4che-dockerfiles/keycloak-quarkus#environment-variables)
    [`WILDFLY_CONSOLE`](https://github.com/dcm4che-dockerfiles/keycloak-quarkus#wildfly_console),
    [`ARCHIVE_HOST`](https://github.com/dcm4che-dockerfiles/keycloak-quarkus#archive_host) and
    [`ARCHIVE_MANAGEMENT_HTTPS_PORT`](https://github.com/dcm4che-dockerfiles/keycloak-quarkus#archive_management_https_port):

    ![](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/keycloak-client-wildfly-console.png)

    Only users with role `ADMINISTRATOR` are permitted to access the WildFly Administration Console.

    Sign out, before verifying that accessing the WildFly Administration Console at `http://<arc-node>:9990` or
    `https://<arc-node>:9993` will redirect you to the Login page of Keycloak. You may sign in with User/Password
    `root`/`changeit`.

6. ##### Verify OIDC client for Keycloak Gatekeeper in Keycloak

    Keycloak docker image `dcm4che/keycloak:18.0.0` and newer creates an OIDC client for Keycloak Gatekeeper for
    securing Kibana on first startup, customizable by [environment variables](https://github.com/dcm4che-dockerfiles/keycloak-quarkus#environment-variables)
    [`KIBANA_CLIENT_ID`](https://github.com/dcm4che-dockerfiles/keycloak-quarkus#kibana_client_id),
    [`KIBANA_CLIENT_SECRET`](https://github.com/dcm4che-dockerfiles/keycloak-quarkus#elastic_client_secret) and
    [`KIBANA_ROOT_URL`](https://github.com/dcm4che-dockerfiles/keycloak-quarkus#elastic_root_url):

    ![](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/keycloak-client-kibana.png)

    with Audience Token Mapper `audience`:

    ![](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/keycloak-client-kibana-mapper.png)

    and Client Credential `changeit`:

    ![](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/keycloak-client-kibana-secret.png)

    which you can/should `Regenerate Secret` and copy the new value for passing it as environment variable
    `PROXY_CLIENT_SECRET` to Keycloak Gatekeeper container in the next step.

7. ##### Start Keycloak Gatekeeper securing Kibana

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
               -e PROXY_DISCOVERY_URL=https://<arc-node>:8843/realms/dcm4che
               -e PROXY_CLIENT_ID=kibana
               -e PROXY_CLIENT_SECRET=<client-secret>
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
    - `-e PROXY_REDIRECTION_URL=https://<arc-node>:8643`, `-e PROXY_DISCOVERY_URL=https://<arc-node>:8843/realms/dcm4che`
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
        image: dcm4che/slapd-dcm4chee:2.6.2-26.1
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
        image: dcm4che/keycloak:18.0.0
        logging:
          driver: gelf
          options:
            gelf-address: "udp://<elk-node>:12201"
            tag: keycloak
        ports:
          - "8843:8843"
        env_file: docker-compose.env
        environment:
          KC_HTTPS_PORT: 8843
          KC_HOSTNAME: <arc-node>
          KEYCLOAK_ADMIN: admin
          KEYCLOAK_ADMIN_PASSWORD: changeit
          KC_LOG: file
          KC_SPI_LOGIN_PROTOCOL_OPENID_CONNECT_LEGACY_LOGOUT_REDIRECT_URI: "true"
          GELF_ENABLED: "true"
          LOGSTASH_HOST: logstash
          KIBANA_ROOT_URL: "https://<arc-node>:8643"
          KEYCLOAK_WAIT_FOR: <db-node>:389 <elk-node>:8514
        volumes:
          - /etc/localtime:/etc/localtime:ro
          - /etc/timezone:/etc/timezone:ro
          - /var/local/dcm4chee-arc/keycloak:/opt/keycloak/data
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
          PROXY_DISCOVERY_URL: https://<arc-node>:8843/realms/dcm4che
          PROXY_CLIENT_ID: kibana
          PROXY_CLIENT_SECRET: <client-secret>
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
      arc:
        image: dcm4che/dcm4chee-arc-psql:5.26.1-secure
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
    AUTH_SERVER_URL=https://<arc-node>:8843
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

4. ##### Verify OIDC client for Archive UI in Keycloak as described [above](#verify-oidc-client-for-archive-ui-in-keycloak).

5. ##### Verify OIDC client for Wildfly Administration Console in Keycloak as described [above](#verify-oidc-client-for-wildfly-administration-console-in-keycloak).

6. ##### Verify OIDC client for Keycloak Gatekeeper in Keycloak as described [above](#verify-oidc-client-for-keycloak-gatekeeper-in-keycloak).

7. ##### (Conditional) Recreate and start the container running Keycloak Gatekeeper with adjusted Client Secret
    If you configured the OCID client for Keycloak Gatekeeper with `Access Type: confidential`, you have to adjust the
    value for the environment variable `PROXY_CLIENT_SECRET` of the `keycloak-gatekeeper` service in
    `docker-compose.yml` to match with the actual value from the `Credentials` tab for the OIDC client in the Realm
    Admin Console of Keycloak and recreate and restart the Keycloak Gatekeeper container by invoking
    ```console
    $ docker-compose -p dcm4chee up -d
    dcm4chee_keycloak_1 is up-to-date
    dcm4chee_arc_1 is up-to-date
    Recreating dcm4chee_keycloak-gatekeeper_1 ... 
    Recreating dcm4chee_keycloak-gatekeeper_1 ... done
    ```
    in the directory containing `docker-compose.yml` and `docker-compose.env`.
