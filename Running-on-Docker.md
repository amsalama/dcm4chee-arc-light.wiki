## Docker images
Repository | Tag(s) | Description
--- | --- | ---
[dcm4che/slapd-dcm4chee](https://hub.docker.com/r/dcm4che/slapd-dcm4chee) | `2.4.44-10.5` | OpenLDAP server (slapd) with schemas and default configuration for dcm4che Archive 5
[dcm4che/postgres-dcm4chee](https://hub.docker.com/r/dcm4che/postgres-dcm4chee) | `9.4-10`, `9.6-10` | PostgreSQL 9.4/9.6 for dcm4che Archive 5
[dcm4che/logstash-dcm4chee](https://hub.docker.com/r/dcm4che/logstash-dcm4chee) | `5.5.1-3` | Logstash 5.5.1 for dcm4che Archive 5.x
[dcm4che/dcm4chee-arc-psql](https://hub.docker.com/r/dcm4che/dcm4chee-arc-psql) | `5.10.5`, `5.10.5-secure`, `5.10.5-secure-ui`, `5.10.5-logstash`, `5.10.5-logstash-secure`, `5.10.5-logstash-secure-ui` | Wildfly 10 with deployed dcm4che Archive 5 for use with PostgreSQL as DB
[dcm4che/keycloak](https://hub.docker.com/r/dcm4che/keycloak) | `3.2.1-1`, `3.2.1-1-logstash` | Keycloak 3.2.1
[dcm4che/keycloak-proxy](https://hub.docker.com/r/dcm4che/keycloak-proxy) | `3.2.1-1` | Keycloak Proxy 3.2.1 for securing access to System and Audit Logs via [Kibana](https://www.elastic.co/products/kibana)
[dcm4che/dcm4che-tools](https://github.com/dcm4che-dockerfiles/dcm4che-tools) | `5.10.5` | dcm4che Library and Tools 


##### Notes:
1. `dcm4che/slapd-dcm4chee` tag is of the form `X.X.X-Y.Y` where `X.X.X` is the version of the included
OpenLDAP server (slapd) and `Y.Y` the minor and patch version number of the included schemas and default configuration,
which have to match with the version of the used Archive docker image.

2. `dcm4che/postgres-dcm4chee` tag is of the form `X.X-Y` where `X.X` is the version of the included PostgreSQL and
`Y` the minor version number of the Archive docker image which match with the intialized datebase schema by this
PostgreSQL docker image.

## Docker Installation

Docker’s installation method differs based on one's platforms. Review
[Docker’s Installation](https://docs.docker.com/installation/#installation) guides for one's respective platform.

If you want to distribute the individual archive components provided by above Docker images over several hosts,
you have to install Docker on each of the hosts.

- [[Run minimum set of archive components on a single host]]

## Use docker-compose to run minimum set of archive components on a single host

Alternatively one may use [Docker Compose](https://docs.docker.com/compose/) to take care for starting all 3 containers:

1. (Optional) Create system groups and users with particular group and user IDs used by the archive components as
    descripted for [Run minimum set of archive components on a single host](#run-minimum-set-of-archive-components-on-a-single-host).

2. Specify the services in a configuration file `docker-compose.yml` (e.g.):

    ```yaml
    version: "3"
    services:
      ldap:
        image: dcm4che/slapd-dcm4chee:2.4.44-10.5
        ports:
          - "389:389"
        env_file: docker-compose.env
        volumes:
          - /etc/localtime:/etc/localtime
          - /var/local/dcm4chee-arc/ldap:/var/lib/ldap
          - /var/local/dcm4chee-arc/slapd.d:/etc/ldap/slapd.d
      db:
        image: dcm4che/postgres-dcm4chee:9.6-10
        ports:
          - "5432:5432"
        env_file: docker-compose.env
        volumes:
          - /etc/localtime:/etc/localtime
          - /var/local/dcm4chee-arc/db:/var/lib/postgresql/data
      arc:
        image: dcm4che/dcm4chee-arc-psql:5.10.5
        ports:
          - "8080:8080"
          - "8443:8443"
          - "9990:9990"
          - "11112:11112"
          - "2575:2575"
        env_file: docker-compose.env
        environment:
          WILDFLY_CHOWN: /opt/wildfly/standalone /storage
          WILDFLY_WAIT_FOR: ldap:389 db:5432
        depends_on:
          - ldap
          - db
        volumes:
          - /etc/localtime:/etc/localtime
          - /var/local/dcm4chee-arc/wildfly:/opt/wildfly/standalone
          - /var/local/dcm4chee-arc/storage:/storage
    ```

3. Specify the environment variables in the referenced file `docker-compose.env` (e.g.):
    ```INI
    STORAGE_DIR=/storage/fs1
    POSTGRES_DB=pacsdb
    POSTGRES_USER=pacs
    POSTGRES_PASSWORD=pacs
    ```

4. Create and start the 3 containers by invoking
    ```console
    $ docker-compose -p dcm4chee up -d
    Creating network "dcm4chee_default" with the default driver
    Creating dcm4chee_ldap_1 ... 
    Creating dcm4chee_db_1 ... 
    Creating dcm4chee_ldap_1
    Creating dcm4chee_db_1 ... done
    Creating dcm4chee_arc_1 ... 
    Creating dcm4chee_arc_1 ... done
    ```
    in the directory containing `docker-compose.yml` and `docker-compose.env`.

5. You may stop all 3 containers by:

    ```console
    $ docker-compose -p dcm4chee stop
    Stopping dcm4chee_arc_1  ... done
    Stopping dcm4chee_db_1   ... done
    Stopping dcm4chee_ldap_1 ... done
    ```

    and start all 3 containers again by:

    ```console
    $ docker-compose -p dcm4chee start
    Starting db   ... done
    Starting ldap ... done
    Starting arc  ... done
    ```

6. You may stop and delete all 3 containers by
    ```console
    $ docker-compose -p dcm4chee down
    Stopping dcm4chee_arc_1  ... done
    Stopping dcm4chee_db_1   ... done
    Stopping dcm4chee_ldap_1 ... done
    Removing dcm4chee_arc_1  ... done
    Removing dcm4chee_db_1   ... done
    Removing dcm4chee_ldap_1 ... done
    Removing network dcm4chee_default
    ```

## Run all archive components with secured UI on a single host

1. Ensure that there is a hostname entry in your DNS server for the docker host.

2. (Optional) Create system groups and users with particular group and user IDs used by the archive components
    on the host:
    ```
    $ sudo -i
    # groupadd -r slapd-dcm4chee --gid=1021 && useradd -r -g slapd-dcm4chee --uid=1021 slapd-dcm4chee
    # groupadd -r postgres-dcm4chee --gid=999 && useradd -r -g postgres-dcm4chee --uid=999 postgres-dcm4chee
    # groupadd -r dcm4chee-arc --gid=1023 && useradd -r -g dcm4chee-arc --uid=1023 dcm4chee-arc
    # groupadd -r keycloak-dcm4chee --gid=1029 && useradd -r -g keycloak-dcm4chee --uid=1029 keycloak-dcm4chee
    # exit
    ```

3. Create a user-defined bridge network

    ```
    $ docker network create dcm4chee_default
    ```

4. Start OpenLDAP Server as descripted for [Run minimum set of archive components on a single host](#run-minimum-set-of-archive-components-on-a-single-host).

5. Start Keycloak Authentication Server

    Launch a container providing preconfigured Keycloak Authentication Server into the created network, e.g:
    ```
    $ docker run --network=dcm4chee_default --name keycloak \
               -p 8880:8880 \
               -p 8843:8843 \
               -p 8990:8990 \
               -e HTTP_PORT=8880 \
               -e HTTPS_PORT=8843 \
               -e MANAGEMENT_HTTP_PORT=8990 \
               -e KEYCLOAK_WAIT_FOR=ldap:389 \
               -v /etc/localtime:/etc/localtime \
               -v /var/local/dcm4chee-arc/keycloak:/opt/keycloak/standalone \
               -d dcm4che/keycloak:3.2.1-1
    ```

    ```
    -p 8880:8880 \
    -p 8843:8843 \
    -p 8990:8990 \
    ```
    publishes the http (`8880`) and https (`8843`) port of Keycloak and the http port (`8990`) of the
    WildFly Administration Console from the container to the host to enable connections from external http(s) clients
    to WildFly.

    That port numbers are set by [environment variables](https://github.com/dcm4che-dockerfiles/keycloak#environment-variables):
    ```
    -e HTTP_PORT=8880 \
    -e HTTPS_PORT=8843 \
    -e MANAGEMENT_HTTP_PORT=8990 \
     ```
    to avoid collisions with the http(s) ports used by Wildfly with the deployed dcm4che Archive 5 application by default.

    If you set the environment variables `LDAP_BASE_DN`, `LDAP_ROOTPASS` for theLDAP server container, you have to set
    that environment variables also for the Keycloak container. Otherwise Keycloak will fail to connect to the LDAP
    Server. 

    `-e KEYCLOAK_WAIT_FOR=ldap:389` delays the start of Keycloak until OpenLDAP is listening on the specified port,
    which prevents error on restart of all containers caused by failures to connect LDAP by Keycloak, before
    OpenLDAP slapd is ready to accept connections.

    Bind mount `-v /etc/localtime:/etc/localtime` duplicates your host timezone inside the container. Otherwise the
    container timezone is UTC.
    
    Bind mount `-v /var/local/dcm4chee-arc/keycloak:/opt/keycloak/standalone` takes care to store the Keycloak server
    configuration in the specified host directory. It is initialized on first container start-up if it is not already
    present in the specified host directory. That ensures that the data does not get lost on deletion and re-creation
    of the Keycloak Server container.

    For further available environment variables of the Keycloak container see
    https://github.com/dcm4che-dockerfiles/keycloak#environment-variables.

    Check the Keycloak server log if Keycloak started successfully:
    ```console
    $ tail -f /var/local/dcm4chee-arc/keycloak/log/server.log 
    2017-09-05 12:04:10,812 INFO  [org.jboss.resteasy.resteasy_jaxrs.i18n] (ServerService Thread Pool -- 57) RESTEASY002210: Adding provider singleton org.keycloak.services.util.ObjectMapperResolver from Application class org.keycloak.services.resources.KeycloakApplication
    2017-09-05 12:04:10,812 INFO  [org.jboss.resteasy.resteasy_jaxrs.i18n] (ServerService Thread Pool -- 57) RESTEASY002220: Adding singleton resource org.keycloak.services.resources.WelcomeResource from Application class org.keycloak.services.resources.KeycloakApplication
    2017-09-05 12:04:10,813 INFO  [org.jboss.resteasy.resteasy_jaxrs.i18n] (ServerService Thread Pool -- 57) RESTEASY002220: Adding singleton resource org.keycloak.services.resources.RealmsResource from Application class org.keycloak.services.resources.KeycloakApplication
    2017-09-05 12:04:10,813 INFO  [org.jboss.resteasy.resteasy_jaxrs.i18n] (ServerService Thread Pool -- 57) RESTEASY002220: Adding singleton resource org.keycloak.services.resources.ServerVersionResource from Application class org.keycloak.services.resources.KeycloakApplication
    2017-09-05 12:04:10,813 INFO  [org.jboss.resteasy.resteasy_jaxrs.i18n] (ServerService Thread Pool -- 57) RESTEASY002220: Adding singleton resource org.keycloak.services.resources.admin.AdminRoot from Application class org.keycloak.services.resources.KeycloakApplication
    2017-09-05 12:04:10,892 INFO  [org.wildfly.extension.undertow] (ServerService Thread Pool -- 57) WFLYUT0021: Registered web context: /auth
    2017-09-05 12:04:10,914 INFO  [org.jboss.as.server] (ServerService Thread Pool -- 47) WFLYSRV0010: Deployed "keycloak-server.war" (runtime-name : "keycloak-server.war")
    2017-09-05 12:04:10,979 INFO  [org.jboss.as] (Controller Boot Thread) WFLYSRV0060: Http management interface listening on http://0.0.0.0:8990/management
    2017-09-05 12:04:10,980 INFO  [org.jboss.as] (Controller Boot Thread) WFLYSRV0051: Admin console listening on http://0.0.0.0:8990
    2017-09-05 12:04:10,980 INFO  [org.jboss.as] (Controller Boot Thread) WFLYSRV0025: Keycloak 3.2.1.Final (WildFly Core 2.0.10.Final) started in 11406ms - Started 450 of 825 services (562 services are lazy, passive or on-demand)
    ```  

6. Start PostgreSQL Server as descripted for [Run minimum set of archive components on a single host](#run-minimum-set-of-archive-components-on-a-single-host).

7. Start Wildfly with deployed dcm4che Archive 5 application with secured UI

    Launch a container providing Wildfly with deployed dcm4che Archive 5 application into the created network, e.g:
    ```
    $ docker run --network=dcm4chee_default --name arc \
               -p 8080:8080 \
               -p 8443:8443 \
               -p 9990:9990 \
               -p 11112:11112 \
               -p 2575:2575 \
               -e POSTGRES_DB=pacsdb \
               -e POSTGRES_USER=pacs \
               -e POSTGRES_PASSWORD=pacs \
               -e WILDFLY_WAIT_FOR="ldap:389 db:5432" \
               -e AUTH_SERVER_URL=https://<docker-host>:8843/auth \
               -v /etc/localtime:/etc/localtime \
               -v /var/local/dcm4chee-arc/wildfly:/opt/wildfly/standalone \
               -d dcm4che/dcm4chee-arc-psql:5.10.5-secure-ui
    ```
    which differs from [Run minimum set of archive components on a single host](#run-minimum-set-of-archive-components-on-a-single-host)
    only by
    - `-e AUTH_SERVER_URL=https://<docker-host>:8843/auth` - you have to replace _<docker-host>_ by the hostname of
      the docker host, which must be resolvable by your DNS server - and
    - `-d dcm4che/dcm4chee-arc-psql:5.10.5-secure-ui` - to select the Docker image for the Archive with secured UI.

    If you set the environment variables `REALM_NAME` or `SSL_REQUIRED` for the Keycloak server container, you have to
    set that environment variables also for the Archive container. Otherwise the background out of band REST invocation
    to Keycloak for user authorization will fail.

    If you want to run more than one Archive container, you have to specify different values for environment variable
    `UI_CLIENT_ID` (default: `dcm4chee-arc-ui`), and register each of the Archive UIs in Keycloak.

8. Register the Archive UI as OIDC client in Keycloak

    Sign in with User/Password `admin`/`admin` at the Realm Admin Console of Keycloak at
    `https://<docker-host>:8843/auth/admin/dcm4che/console` - you have to replace _<docker-host>_ by the hostname of
    the docker host. If you changed the default realm name: `dcm4che` by environment variable `REALM_NAME` for the
    Keycloak and the Archive Container, you also have to replace `dcm4che` by the that value in the URL.

    [Create an OIDC client](http://www.keycloak.org/docs/3.2/server_admin/topics/clients/client-oidc.html) with 
    `dcm4chee-arc-ui` - or the value you specified as `UI_CLIENT_ID` for the Archive container - as `Client ID`
    and `https://<docker-host>:8443/dcm4chee-arc/ui2` as `Root URL`.

    If you want to be able to access the Archive UI also at `http://<docker-host>:8080/dcm4chee-arc/ui2`, you have to
    add `http://<docker-host>:8080/dcm4chee-arc/ui2/*` as `Valid Redirect URI` in the client `Settings` tab:
 
    [[/images/keycloak-client-dcm4chee-arc-ui.png]]

    Sign out, before verifying that accessing the Archive UI at `http://<docker-host>:8080/dcm4chee-arc/ui2` or
    `https://<docker-host>:8443/dcm4chee-arc/ui2` will redirect you to the Log in page of Keycloak. You may
    sign in with User/Password `admin`/`admin` or `user`/`user`.

    Every user can change her password and other account settings via `Edit Account` in the `Sign-in Tools` in the
    upper right corner of the Archive UI. Users with `admin` role find there also a link `Admin Realm` to the
    Realm Admin Console of Keycloak.

9. (Optional) Send CT images to the Archive using [dcm4che/dcm4che-tools](https://github.com/dcm4che-dockerfiles/dcm4che-tools)
    as descripted for [Run minimum set of archive components on a single host](#run-minimum-set-of-archive-components-on-a-single-host).

10. You may stop all 4 containers by:

    ```
    $ docker stop ldap keycloak db arc
    ```

    and start all 3 containers again by:

    ```
    $ docker start ldap keycloak db arc
    ```

11. You may delete the stopped containers by
    ```
    $ docker rm -v ldap keycloak db arc
    ```

    You may delete the created bridge network by
    ```
    $ docker network rm dcm4chee_default
    ```

## Use docker-compose to run all archive components with secured UI on a single host

Alternatively one may use [Docker Compose](https://docs.docker.com/compose/) to take care for starting all 4 containers:

1. Ensure that there is a hostname entry in your DNS server for the docker host.

2. (Optional) Create system groups and users with particular group and user IDs used by the archive components as
    descripted for [Run all archive components with secured UI on a single host](#run-all-archive-components-with-secured-ui-on-a-single-host).

3. Specify the services in a configuration file `docker-compose.yml` (e.g.):

    ```yaml
    version: "3"
    services:
      ldap:
        image: dcm4che/slapd-dcm4chee:2.4.44-10.5
        ports:
          - "389:389"
        env_file: docker-compose.env
        volumes:
          - /etc/localtime:/etc/localtime
          - /var/local/dcm4chee-arc/ldap:/var/lib/ldap
          - /var/local/dcm4chee-arc/slapd.d:/etc/ldap/slapd.d
      keycloak:
        image: dcm4che/keycloak:3.2.1-1
        ports:
          - "8880:8880"
          - "8843:8843"
          - "8990:8990"
        env_file: docker-compose.env
        environment:
          HTTP_PORT: 8880
          HTTPS_PORT: 8843
          MANAGEMENT_HTTP_PORT: 8990
          KEYCLOAK_WAIT_FOR: ldap:389
        depends_on:
          - ldap
        volumes:
          - /etc/localtime:/etc/localtime
          - /var/local/dcm4chee-arc/keycloak:/opt/keycloak/standalone
      db:
        image: dcm4che/postgres-dcm4chee:9.6-10
        ports:
          - "5432:5432"
        env_file: docker-compose.env
        volumes:
          - /etc/localtime:/etc/localtime
          - /var/local/dcm4chee-arc/db:/var/lib/postgresql/data
      arc:
        image: dcm4che/dcm4chee-arc-psql:5.10.5-secure-ui
        ports:
          - "8080:8080"
          - "8443:8443"
          - "9990:9990"
          - "11112:11112"
          - "2575:2575"
        env_file: docker-compose.env
        environment:
          WILDFLY_CHOWN: /opt/wildfly/standalone /storage
          WILDFLY_WAIT_FOR: ldap:389 db:5432
        depends_on:
          - ldap
          - keycloak
          - db
        volumes:
          - /etc/localtime:/etc/localtime
          - /var/local/dcm4chee-arc/wildfly:/opt/wildfly/standalone
          - /var/local/dcm4chee-arc/storage:/storage
    ```

4. Specify the environment variables in the referenced file `docker-compose.env` (e.g.):
    ```INI
    STORAGE_DIR=/storage/fs1
    POSTGRES_DB=pacsdb
    POSTGRES_USER=pacs
    POSTGRES_PASSWORD=pacs
    AUTH_SERVER_URL=https://<docker-host>:8843/auth
    ```
    you have to replace _<docker-host>_ by the hostname of the docker host, which must be resolvable by your DNS server.

5. Create and start the 4 containers by invoking
    ```console
    $ docker-compose -p dcm4chee up -d
    Creating network "dcm4chee_default" with the default driver
    Creating dcm4chee_db_1 ... 
    Creating dcm4chee_ldap_1 ... 
    Creating dcm4chee_db_1
    Creating dcm4chee_ldap_1 ... done
    Creating dcm4chee_keycloak_1 ... 
    Creating dcm4chee_keycloak_1 ... done
    Creating dcm4chee_arc_1 ... 
    Creating dcm4chee_arc_1 ... done
    ```
    in the directory containing `docker-compose.yml` and `docker-compose.env`.

6. Register the Archive UI as OIDC client in Keycloak as descripted for
    [Run all archive components with secured UI on a single host](#run-all-archive-components-with-secured-ui-on-a-single-host).

7. You may stop all 4 containers by:
    ```console
    $ docker-compose -p dcm4chee stop
    Stopping dcm4chee_arc_1      ... done
    Stopping dcm4chee_keycloak_1 ... done
    Stopping dcm4chee_ldap_1     ... done
    Stopping dcm4chee_db_1       ... done
    ```

    and start all 4 containers again by:
    ```console
    $ docker-compose -p dcm4chee start
    Starting db       ... done
    Starting ldap     ... done
    Starting keycloak ... done
    Starting arc      ... done
    ```

8. You may stop and delete all 4 containers by
    ```console
    $ docker-compose -p dcm4chee down
    Stopping dcm4chee_arc_1      ... done
    Stopping dcm4chee_keycloak_1 ... done
    Stopping dcm4chee_ldap_1     ... done
    Stopping dcm4chee_db_1       ... done
    Removing dcm4chee_arc_1      ... done
    Removing dcm4chee_keycloak_1 ... done
    Removing dcm4chee_ldap_1     ... done
    Removing dcm4chee_db_1       ... done
    Removing network dcm4chee_default
    ```

## Run all archive components with secured UI and storing System and Audit logs in [Elasticsearch](https://www.elastic.co/products/elasticsearch) on a single host

1. Ensure that there is a hostname entry in your DNS server for the docker host.

2. (Optional) Create system groups and users with particular group and user IDs used by the archive components as
    descripted for [Run all archive components with secured UI on a single host](#run-all-archive-components-with-secured-ui-on-a-single-host).

    You will propably not be able to create a system group and user matching the elasticsearch user and group of the
    Elasticsearch container, because the used (u/g)id: `102` is typically already assigned to another system user/group
    on your host:

    ```console 
    $ sudo groupadd -r elasticsearch-dcm4chee --gid=102
    groupadd: GID '102' already exists
    ```

3. Create a user-defined bridge network

    ```
    $ docker network create dcm4chee_default
    ```

4. Start Elasticsearch

    Launch a container providing Elasticsearch into the created network, e.g:
    ```
    $ docker run --network=dcm4chee_default --name elasticsearch \
               -p 9200:9200 \
               -p 9300:9300 \
               -v /etc/localtime:/etc/localtime \
               -v /var/local/dcm4chee-arc/elasticsearch:/usr/share/elasticsearch/data \
               -d elasticsearch:5.5.1
    ```

    ```
    -p 9200:9200 \
    -p 9300:9300 \
    ```
    publishes the REST (`9200`) and the node communication (`9300`) port of Elasticsearch from the container to the host
    to enable external applications to access Elasticsearch. It is not required for running the Archive, because the 
    Logstash and the Kibana container connects to Elasticsearch over the created bridge network.

    Bind mount `-v /etc/localtime:/etc/localtime` duplicates your host timezone inside the container. Otherwise the
    container timezone is UTC.
    
    Bind mount `-v /var/local/dcm4chee-arc/elasticsearch:/usr/share/elasticsearch/data` takes care to store the data
    in the specified host directory. It is initialized on first container start-up if it is not already
    present in the specified host directory. That ensures that the data does not get lost on deletion and re-creation
    of the Elasticsearch container.

5. Start Kibana

    Launch a container providing Kibana into the created network, e.g:
    ```
    $ docker run --network=dcm4chee_default --name kibana \
               -v /etc/localtime:/etc/localtime \
               -d kibana:5.5.1
    ```

    You may enable accessing Kibana from any web browser without user authentication publishing the http port of Kibana
    from the container to the host by `-p 5601:5601`.
    
    Otherwise web browsers have to access Kibana via the Keycloak Proxy which provides the User Authentication against
    Keycloak and which forwards HTTP requests from authorized users to Kibana over the created bridge network.

    Bind mount `-v /etc/localtime:/etc/localtime` duplicates your host timezone inside the container. Otherwise the
    container timezone is UTC.

6. Start Logstash

    Launch a container providing Logstash into the created network, e.g:
    ```
    $ docker run --network=dcm4chee_default --name logstash \
               -p 12201:12201/udp \
               -p 8514:8514/udp \
               -p 8514:8514 \
               -v /etc/localtime:/etc/localtime \
               -d dcm4che/logstash-dcm4chee:5.5.1-3
    ```

    ```
    -p 12201:12201/udp \
    -p 8514:8514/udp \
    -p 8514:8514 \
    ```
    publishes the configured GELF Logger (`12201`) and Syslog (`8514`) port of Logstash from the container to the host
    to enable external applications to also connect to those ports. It is not required for running the Archive, because
    the containers providing Keycloak, the Keycloak Proxy and the Archive application connects to Logstash over the
    created bridge network.

    Bind mount `-v /etc/localtime:/etc/localtime` duplicates your host timezone inside the container. Otherwise the
    container timezone is UTC.

7. Start OpenLDAP Server

    Launch a container providing the LDAP server into the created network, e.g:
    ```
    $ docker run --network=dcm4chee_default --name ldap \
               -p 389:389 \
               -e SYSLOG_HOST=logstash \
               -e SYSLOG_PORT=8514 \
               -e SYSLOG_PROTOCOL=TLS \
               -v /etc/localtime:/etc/localtime \
               -v /var/local/dcm4chee-arc/ldap:/var/lib/ldap \
               -v /var/local/dcm4chee-arc/slapd.d:/etc/ldap/slapd.d \
               -d dcm4che/slapd-dcm4chee:2.4.44-10.5
    ```
    which differs from [Run minimum set of archive components on a single host](#run-minimum-set-of-archive-components-on-a-single-host)
    only by
    ```
    -e SYSLOG_HOST=logstash
    -e SYSLOG_PORT=8514
    -e SYSLOG_PROTOCOL=TLS
    ```
    which specifies to emit audit logs to the Logstash container, using TLS (default: UDP).

8. Start Keycloak Authentication Server

    Launch a container providing preconfigured Keycloak Authentication Server into the created network, e.g:
    ```
    $ docker run --network=dcm4chee_default --name keycloak \
               -p 8880:8880 \
               -p 8843:8843 \
               -p 8990:8990 \
               -e HTTP_PORT=8880 \
               -e HTTPS_PORT=8843 \
               -e MANAGEMENT_HTTP_PORT=8990 \
               -e KEYCLOAK_WAIT_FOR="ldap:389 logstash:8514" \
               -v /etc/localtime:/etc/localtime \
               -v /var/local/dcm4chee-arc/keycloak:/opt/keycloak/standalone \
               -d dcm4che/keycloak:3.2.1-1-logstash
    ```
    which differs from [Run all archive components with secured UI on a single host](#run-all-set-of-archive-components-with-secured-ui-on-a-single-host)
    by
    - `-e KEYCLOAK_WAIT_FOR="ldap:389 logstash:8514"` - delays the start of Keycloak until OpenLDAP **and Logstash**
      are listening on the specified ports.
    - `-d dcm4che/keycloak:3.2.1-1-logstash` - to select the Docker image for Keycloak with pre-configured
      [GELF Logger](http://logging.paluch.biz/examples/wildfly.html) to emit System logs to Logstash.

9. Start Keycloak Proxy Server securing Kibana

    Launch a container providing Keycloak Proxy Server securing Kibana into the created network, e.g:
    ```
    $ docker run --network=dcm4chee_default --name keycloak-proxy \
               -p 8601:8601 \
               -p 8643:8643 \
               -e HTTP_PORT=8601 \
               -e HTTPS_PORT=8643 \
               -e AUTH_SERVER_URL=https://<docker-host>:8843/auth \
               -v /etc/localtime:/etc/localtime \
               -d dcm4che/keycloak-proxy:3.2.1-1
    ```

    ```
    -p 8601:8601 \
    -p 8643:8643 \
    ```
    publishes the http (`8601`) and https (`8643`) port of the Keycloak Proxy from the container to the host to enable
    connections from external http(s) clients to the Keycloak Proxy.

    That port numbers are set by [environment variables](https://github.com/dcm4che-dockerfiles/keycloak-proxy#environment-variables):
    ```
    -e HTTP_PORT=8601 \
    -e HTTPS_PORT=8643 \
     ```
    to avoid collisions with the http(s) ports used by Wildfly with the deployed dcm4che Archive 5 application by default.

    `-e AUTH_SERVER_URL=https://<docker-host>:8843/auth` - you have to replace _<docker-host>_ by the hostname of
    the docker host, which must be resolvable by your DNS server - specifies Keycloak to redirect requests from not
    logged in users to Keycloak's Login Page.

    Bind mount `-v /etc/localtime:/etc/localtime` duplicates your host timezone inside the container. Otherwise the
    container timezone is UTC.

10. Start PostgreSQL Server as descripted for [Run minimum set of archive components on a single host](#run-minimum-set-of-archive-components-on-a-single-host).

11. Start Wildfly with deployed dcm4che Archive 5 application with secured UI

    Launch a container providing Wildfly with deployed dcm4che Archive 5 application into the created network, e.g:
    ```
    $ docker run --network=dcm4chee_default --name arc \
               -p 8080:8080 \
               -p 8443:8443 \
               -p 9990:9990 \
               -p 11112:11112 \
               -p 2575:2575 \
               -e POSTGRES_DB=pacsdb \
               -e POSTGRES_USER=pacs \
               -e POSTGRES_PASSWORD=pacs \
               -e WILDFLY_WAIT_FOR="ldap:389 db:5432 logstash:8514" \
               -e AUTH_SERVER_URL=https://<docker-host>:8843/auth \
               -v /etc/localtime:/etc/localtime \
               -v /var/local/dcm4chee-arc/wildfly:/opt/wildfly/standalone \
               -d dcm4che/dcm4chee-arc-psql:5.10.5-logstash-secure-ui
    ```
    which differs from [Run all archive components with secured UI on a single host](#run-all-set-of-archive-components-with-secured-ui-on-a-single-host)
    only by
    - `-e WILDFLY_WAIT_FOR="ldap:389 db:5432 logstash:8514"` - delays the start of Wildfly until OpenLDAP slapd,
      PostgreSQL **and Logstash** are listening on the specified ports.
    - `-d dcm4che/dcm4chee-arc-psql:5.10.5-logstash-secure-ui` - to select the Docker image for the Archive with
      secured UI and pre-configured [GELF Logger](http://logging.paluch.biz/examples/wildfly.html) to emit System logs
      to Logstash.

12. Register the Archive UI as OIDC client in Keycloak as descripted for
    [Run all archive components with secured UI on a single host](#run-all-set-of-archive-components-with-secured-ui-on-a-single-host)

13. Register the Keyclock Proxy as OIDC client in Keycloak

    Sign in with User/Password `admin`/`admin` at the Realm Admin Console of Keycloak at
    `https://<docker-host>:8843/auth/admin/dcm4che/console` - you have to replace _<docker-host>_ by the hostname of
    the docker host. If you changed the default realm name: `dcm4che` by environment variable `REALM_NAME` for the
    Keycloak, the Keycloak Proxy and the Archive Container, you also have to replace `dcm4che` by the that value in
    the URL.

    [Create an OIDC client](http://www.keycloak.org/docs/3.2/server_admin/topics/clients/client-oidc.html) with 
    `kibana` - or the value you specified as `CLIENT_ID` for the Keycloak Proxy container - as `Client ID`
    and `https://<docker-host>:8643` as `Root URL`.

    If you want to be able to access Kibana also at `http://<docker-host>:8601`, you have to add
    `http://<docker-host>:8601/*` as `Valid Redirect URI` in the client `Settings` tab:
 
    [[/images/keycloak-client-kibana.png]]

    Sign out, before verifying that accessing Kibana at `http://<docker-host>:8601` or `https://<docker-host>:8643`
    will redirect you to the Log in page of Keycloak. You may sign in with User/Password `admin`/`admin`.

14. (Optional) Send CT images to the Archive using [dcm4che/dcm4che-tools](https://github.com/dcm4che-dockerfiles/dcm4che-tools)
    as descripted for [Run minimum set of archive components on a single host](#run-minimum-set-of-archive-components-on-a-single-host).

15. You may stop all 8 containers by:

    ```
    $ docker stop elasticsearch kibana logstash ldap keycloak keycloak-proxy db arc
    ```

    and start all 8 containers again by:

    ```
    $ docker start elasticsearch kibana logstash ldap keycloak keycloak-proxy db arc
    ```

16. You may delete the stopped containers by
    ```
    $ docker rm -v elasticsearch kibana logstash ldap keycloak keycloak-proxy db arc
    ```

    You may delete the created bridge network by
    ```
    $ docker network rm dcm4chee_default
    ```

## Use docker-compose to run all archive components with secured UI and storing System and Audit logs in [Elasticsearch](https://www.elastic.co/products/elasticsearch) on a single host

Alternatively one may use [Docker Compose](https://docs.docker.com/compose/) to take care for starting all 8 containers:

1. Ensure that there is a hostname entry in your DNS server for the docker host.

2. (Optional) Create system groups and users with particular group and user IDs used by the archive components as
    descripted for [Run all archive components with secured UI on a single host](#run-all-archive-components-with-secured-ui-on-a-single-host).

3. Specify the services in a configuration file `docker-compose.yml` (e.g.):

    ```yaml
    version: "3"
    services:
      elasticsearch:
        image: elasticsearch:5.5.1
        ports:
          - "9200:9200"
          - "9300:9300"
        volumes:
          - /etc/timezone:/etc/timezone
          - /etc/localtime:/etc/localtime
          - /var/local/dcm4chee-arc/elasticsearch:/usr/share/elasticsearch/data
      kibana:
        image: kibana:5.5.1
        ports:
          - "5601:5601"
        depends_on:
          - elasticsearch
        volumes:
          - /etc/timezone:/etc/timezone
          - /etc/localtime:/etc/localtime
      logstash:
        image: dcm4che/logstash-dcm4chee:5.5.1-3
        ports:
          - "12201:12201/udp"
          - "8514:8514/udp"
          - "8514:8514"
        depends_on:
          - elasticsearch
        volumes:
          - /etc/timezone:/etc/timezone
          - /etc/localtime:/etc/localtime
      ldap:
        image: dcm4che/slapd-dcm4chee:2.4.44-10.5
        ports:
          - "389:389"
        env_file: docker-compose.env
        volumes:
          - /etc/localtime:/etc/localtime
          - /var/local/dcm4chee-arc/ldap:/var/lib/ldap
          - /var/local/dcm4chee-arc/slapd.d:/etc/ldap/slapd.d
      keycloak:
        image: dcm4che/keycloak:3.2.1-1-logstash
        ports:
          - "8880:8880"
          - "8843:8843"
          - "8990:8990"
        env_file: docker-compose.env
        environment:
          HTTP_PORT: 8880
          HTTPS_PORT: 8843
          MANAGEMENT_HTTP_PORT: 8990
          KEYCLOAK_WAIT_FOR: ldap:389 logstash:8514
        depends_on:
          - ldap
          - logstash
        volumes:
          - /etc/localtime:/etc/localtime
          - /var/local/dcm4chee-arc/keycloak:/opt/keycloak/standalone
      keycloak-proxy:
        image: dcm4che/keycloak-proxy:3.2.1-1
        ports:
          - "8601:8601"
          - "8643:8643"
        env_file: docker-compose.env
        environment:
          HTTP_PORT: 8601
          HTTPS_PORT: 8643
        depends_on:
          - kibana
          - keycloak
        volumes:
          - /etc/timezone:/etc/timezone
          - /etc/localtime:/etc/localtime
      db:
        image: dcm4che/postgres-dcm4chee:9.6-10
        ports:
          - "5432:5432"
        env_file: docker-compose.env
        volumes:
          - /etc/localtime:/etc/localtime
          - /var/local/dcm4chee-arc/db:/var/lib/postgresql/data
      arc:
        image: dcm4che/dcm4chee-arc-psql:5.10.5-logstash-secure-ui
        ports:
          - "8080:8080"
          - "8443:8443"
          - "9990:9990"
          - "11112:11112"
          - "2575:2575"
        env_file: docker-compose.env
        environment:
          WILDFLY_CHOWN: /opt/wildfly/standalone /storage
          WILDFLY_WAIT_FOR: ldap:389 db:5432 logstash:8514
        depends_on:
          - ldap
          - keycloak
          - db
          - logstash
        volumes:
          - /etc/localtime:/etc/localtime
          - /var/local/dcm4chee-arc/wildfly:/opt/wildfly/standalone
          - /var/local/dcm4chee-arc/storage:/storage
    ```

4. Specify the environment variables in the referenced file `docker-compose.env` (e.g.):
    ```INI
    SYSLOG_HOST=logstash
    SYSLOG_PORT=8514
    SYSLOG_PROTOCOL=TLS
    STORAGE_DIR=/storage/fs1
    POSTGRES_DB=pacsdb
    POSTGRES_USER=pacs
    POSTGRES_PASSWORD=pacs
    AUTH_SERVER_URL=https://<docker-host>:8843/auth
    ```
    you have to replace _<docker-host>_ by the hostname of the docker host, which must be resolvable by your DNS server.

5. Create and start the 8 containers by invoking
    ```console
    $ docker-compose -p dcm4chee up -d
    Creating network "dcm4chee_default" with the default driver
    Creating dcm4chee_db_1 ... 
    Creating dcm4chee_ldap_1 ... 
    Creating dcm4chee_elasticsearch_1 ... 
    Creating dcm4chee_db_1
    Creating dcm4chee_ldap_1
    Creating dcm4chee_elasticsearch_1 ... done
    Creating dcm4chee_kibana_1 ... 
    Creating dcm4chee_ldap_1 ... done
    Creating dcm4chee_logstash_1
    Creating dcm4chee_logstash_1 ... done
    Creating dcm4chee_kibana_1 ... done
    Creating dcm4chee_keycloak_1 ... done
    Creating dcm4chee_keycloak-proxy_1 ... 
    Creating dcm4chee_arc_1 ... 
    Creating dcm4chee_keycloak-proxy_1
    Creating dcm4chee_arc_1 ... done
    ```
    in the directory containing `docker-compose.yml` and `docker-compose.env`.

6. Register the Archive UI as OIDC client in Keycloak as descripted for
    [Run all archive components with secured UI on a single host](#run-all-archive-components-with-secured-ui-on-a-single-host).

7. Register the Keyclock Proxy as OIDC client in Keycloak as descripted for
    [Run all archive components with secured UI and storing System and Audit logs in Elasticsearch on a single host](#run-all-archive-components-with-secured-ui-and-storing-system-and-audit-logs-in-elasticsearch-on-a-single-host).

8. You may stop all 8 containers by:
    ```console
    $ docker-compose -p dcm4chee stop
    Stopping dcm4chee_arc_1            ... done
    Stopping dcm4chee_keycloak-proxy_1 ... done
    Stopping dcm4chee_keycloak_1       ... done
    Stopping dcm4chee_kibana_1         ... done
    Stopping dcm4chee_logstash_1       ... done
    Stopping dcm4chee_elasticsearch_1  ... done
    Stopping dcm4chee_db_1             ... done
    Stopping dcm4chee_ldap_1           ... done
    ```

    and start all 8 containers again by:
    ```console
    $ docker-compose -p dcm4chee start
    Starting db             ... done
    Starting elasticsearch  ... done
    Starting kibana         ... done
    Starting ldap           ... done
    Starting logstash       ... done
    Starting keycloak       ... done
    Starting keycloak-proxy ... done
    Starting arc            ... done
    ```

9. You may stop and delete all 8 containers by
    ```console
    $ docker-compose -p dcm4chee down
    Stopping dcm4chee_arc_1            ... done
    Stopping dcm4chee_keycloak-proxy_1 ... done
    Stopping dcm4chee_keycloak_1       ... done
    Stopping dcm4chee_kibana_1         ... done
    Stopping dcm4chee_logstash_1       ... done
    Stopping dcm4chee_elasticsearch_1  ... done
    Stopping dcm4chee_db_1             ... done
    Stopping dcm4chee_ldap_1           ... done
    Removing dcm4chee_arc_1            ... done
    Removing dcm4chee_keycloak-proxy_1 ... done
    Removing dcm4chee_keycloak_1       ... done
    Removing dcm4chee_kibana_1         ... done
    Removing dcm4chee_logstash_1       ... done
    Removing dcm4chee_elasticsearch_1  ... done
    Removing dcm4chee_db_1             ... done
    Removing dcm4chee_ldap_1           ... done
    Removing network dcm4chee_default
    ```

## Web Service URLs
- Archive UI: `http://<docker-host>:8080/dcm4chee-arc/ui2` - if secured, login with

    Username | Password | Role
    --- | --- | ---
    `user` | `user` | `user`
    `admin` | `admin` | `user` + `admin`
- Wildfly Administration Console: `http://<docker-host>:9990`, login with Username: `admin`, Password: `admin`.
- DICOM QIDO-RS Base URL: `http://<docker-host>:8080/dcm4chee-arc/aets/DCM4CHEE/rs`
- DICOM STOW-RS Base URL: `http://<docker-host>:8080/dcm4chee-arc/aets/DCM4CHEE/rs`
- DICOM WADO-RS Base URL: `http://<docker-host>:8080/dcm4chee-arc/aets/DCM4CHEE/rs`
- DICOM WADO-URI: `http://<docker-host>:8080/dcm4chee-arc/aets/DCM4CHEE/wado`
- IHE XDS-I Retrieve Imaging Document Set: `http://<docker-host>:8080/dcm4chee-arc/xdsi/ImagingDocumentSource`
