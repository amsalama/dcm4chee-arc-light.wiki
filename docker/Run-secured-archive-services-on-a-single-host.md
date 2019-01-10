###### Secured Archive services using [Keycloak](http://www.keycloak.org/) as Authentication Server

[[/images/secured-archive-services.png]]

##### Ensure that there is a hostname entry in your DNS server for the docker host.

##### (Optional) Create system groups and users with particular group and user IDs used by the archive services on the host

```
$ sudo -i
# groupadd -r slapd-dcm4chee --gid=1021 && useradd -r -g slapd-dcm4chee --uid=1021 slapd-dcm4chee
# groupadd -r postgres-dcm4chee --gid=999 && useradd -r -g postgres-dcm4chee --uid=999 postgres-dcm4chee
# groupadd -r dcm4chee-arc --gid=1023 && useradd -r -g dcm4chee-arc --uid=1023 dcm4chee-arc
# groupadd -r keycloak-dcm4chee --gid=1029 && useradd -r -g keycloak-dcm4chee --uid=1029 keycloak-dcm4chee
# exit
```

Continue using [Docker Command Line](#use-docker-commandline) or [Docker Compose](#use-docker-compose) alternatively:

### [Use Docker Command Line](https://docs.docker.com/engine/reference/commandline/cli/)

1. ##### Create an user-defined bridge network

    ```
    $ docker network create dcm4chee_default
    ```

2. ##### Start OpenLDAP Server as descripted in [Run minimum set of archive services on a single host](Run-minimum-set-of-archive-services-on-a-single-host#start-openldap-server).

3. ##### Start Keycloak Authentication Server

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
               -v /etc/localtime:/etc/localtime:ro \
               -v /etc/timezone:/etc/timezone:ro \
               -v /var/local/dcm4chee-arc/keycloak:/opt/keycloak/standalone \
               -d dcm4che/keycloak:4.6.0-15.1
    ```

    ```
    -p 8880:8880 \
    -p 8843:8843 \
    -p 8990:8990 \
    ```
    publishes the http (`8880`) and https (`8843`) port of Keycloak and the http port (`8990`) of the
    WildFly Administration Console from the container to the host to enable connections from external http(s) clients
    to WildFly.

    That port numbers are set by:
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

    For further available environment variables of the Keycloak container see
    https://github.com/dcm4che-dockerfiles/keycloak#environment-variables.

    Bind mount `-v /etc/localtime:/etc/localtime:ro` and `-v /etc/timezone:/etc/timezone:ro` duplicates your
    host timezone inside the container. Otherwise the container timezone is UTC. **Attention:** If there is no
    `/etc/timezone` on your host, you have to create one (e.g.: `$ echo "Europe/Vienna" > /etc/timezone`) before
    launching the container, otherwise the container will not start.
    
    Bind mount `-v /var/local/dcm4chee-arc/keycloak:/opt/keycloak/standalone` takes care to store the Keycloak server
    configuration in the specified host directory. It is initialized on first container start-up if it is not already
    present in the specified host directory. That ensures that the data does not get lost on deletion and re-creation
    of the Keycloak Server container.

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
    2017-09-05 12:04:10,980 INFO  [org.jboss.as] (Controller Boot Thread) WFLYSRV0025: Keycloak 3.4.0.Final (WildFly Core 2.0.10.Final) started in 11406ms - Started 450 of 825 services (562 services are lazy, passive or on-demand)
    ```  

4. ##### Start PostgreSQL Server as descripted in [Run minimum set of archive services on a single host](Run-minimum-set-of-archive-services-on-a-single-host#start-postgresql-server).

5. ##### Start Wildfly with deployed dcm4che Archive 5 application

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
               -v /etc/localtime:/etc/localtime:ro \
               -v /etc/timezone:/etc/timezone:ro \
               -v /var/local/dcm4chee-arc/wildfly:/opt/wildfly/standalone \
               -d dcm4che/dcm4chee-arc-psql:5.15.1-secure
    ```
    which differs from [Run minimum set of archive services on a single host](Run-minimum-set-of-archive-services-on-a-single-host#start-wildfly-with-deployed-dcm4che-archive-5-application)
    only by
    - `-e AUTH_SERVER_URL=https://<docker-host>:8843/auth` - you have to replace _\<docker-host>_ by the hostname of
      the docker host, which must be resolvable by your DNS server - and
    - `-d dcm4che/dcm4chee-arc-psql:5.15.1-secure` - to select the Docker image for the Archive with secured UI and
      secured RESTful services. If you want to secure the Archive UI without securing the RESTful services use
      `-d dcm4che/dcm4chee-arc-psql:5.15.1-secure-ui` instead.

    If you set the environment variables `REALM_NAME` or `SSL_REQUIRED` for the Keycloak server container, you have to
    set that environment variables also for the Archive container. Otherwise the background out of band REST invocation
    to Keycloak for user authorization will fail.

    If you want to run more than one Archive container, you have to specify different values for environment variable
    `UI_CLIENT_ID` (default: `dcm4chee-arc-ui`), and register each of the Archive UIs in Keycloak.

6. ##### Register the Archive UI as OIDC client in Keycloak

    Sign in with User/Password `admin`/`admin` at the Realm Admin Console of Keycloak at
    `https://<docker-host>:8843/auth/admin/dcm4che/console` - you have to replace _\<docker-host>_ by the hostname of
    the docker host. If you changed the default realm name: `dcm4che` by environment variable `REALM_NAME` for the
    Keycloak and the Archive Container, you also have to replace `dcm4che` by the that value in the URL.

    [Create an OIDC client](https://www.keycloak.org/docs/latest/server_admin/index.html#oidc-clients) with 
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

7. ##### (Optional) Send CT images to the Archive using [dcm4che/dcm4che-tools](https://github.com/dcm4che-dockerfiles/dcm4che-tools) as descripted in [Run minimum set of archive services on a single host](Run-minimum-set-of-archive-services-on-a-single-host#optional-send-ct-images-to-the-archive-using-dcm4chedcm4che-tools).

8. ##### You may stop all 4 containers by:
    ```
    $ docker stop ldap keycloak db arc
    ```

    and start all 3 containers again by:

    ```
    $ docker start ldap keycloak db arc
    ```

9. ##### You may delete the stopped containers by
    ```
    $ docker rm -v ldap keycloak db arc
    ```

    You may delete the created bridge network by
    ```
    $ docker network rm dcm4chee_default
    ```

## Use [Docker Compose](https://docs.docker.com/compose)

Alternatively to [Docker Command Line](#use-docker-commandline) one may use
[Docker Compose](https://docs.docker.com/compose/) to take care for starting all 4 containers:

1. ##### Specify the services in a configuration file `docker-compose.yml` (e.g.):
    ```yaml
    version: "3"
    services:
      ldap:
        image: dcm4che/slapd-dcm4chee:2.4.44-15.1
        logging:
          driver: json-file
          options:
            max-size: "10m"
        ports:
          - "389:389"
          - "636:636"
        env_file: docker-compose.env
        volumes:
          - /etc/localtime:/etc/localtime:ro
          - /etc/timezone:/etc/timezone:ro
          - /var/local/dcm4chee-arc/ldap:/var/lib/ldap
          - /var/local/dcm4chee-arc/slapd.d:/etc/ldap/slapd.d
      keycloak:
        image: dcm4che/keycloak:4.6.0-15.1
        logging:
          driver: json-file
          options:
            max-size: "10m"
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
          - /etc/localtime:/etc/localtime:ro
          - /etc/timezone:/etc/timezone:ro
          - /var/local/dcm4chee-arc/keycloak:/opt/keycloak/standalone
      db:
        image: dcm4che/postgres-dcm4chee:11.1-15
        logging:
          driver: json-file
          options:
            max-size: "10m"
        ports:
          - "5432:5432"
        env_file: docker-compose.env
        volumes:
          - /etc/localtime:/etc/localtime:ro
          - /etc/timezone:/etc/timezone:ro
          - /var/local/dcm4chee-arc/db:/var/lib/postgresql/data
      arc:
        image: dcm4che/dcm4chee-arc-psql:5.15.1-secure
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
          - /etc/localtime:/etc/localtime:ro
          - /etc/timezone:/etc/timezone:ro
          - /var/local/dcm4chee-arc/wildfly:/opt/wildfly/standalone
          - /var/local/dcm4chee-arc/storage:/storage
    ```

2. ##### Specify the environment variables in the referenced file `docker-compose.env` (e.g.):
    ```INI
    STORAGE_DIR=/storage/fs1
    POSTGRES_DB=pacsdb
    POSTGRES_USER=pacs
    POSTGRES_PASSWORD=pacs
    AUTH_SERVER_URL=https://<docker-host>:8843/auth
    ```
    you have to replace _\<docker-host>_ by the hostname of the docker host, which must be resolvable by your DNS server.

3. ##### Create and start the 4 containers by invoking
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

4. ##### Register the Archive UI as OIDC client in Keycloak as descripted for [above](#register-the-archive-ui-as-oidc-client-in-keycloak).

5. ##### You may stop all 4 containers by:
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

6. ##### You may stop and delete all 4 containers by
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
