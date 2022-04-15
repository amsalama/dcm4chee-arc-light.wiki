###### Secured Archive services using [Keycloak](http://www.keycloak.org/) as Authentication Server

![](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/uml/secured-archive-services.svg)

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

Continue using [Docker Command Line](#use-docker-command-line) or [Docker Compose](#use-docker-compose) alternatively:

### [Use Docker Command Line](https://docs.docker.com/engine/reference/commandline/cli/)

1. ##### Create an user-defined bridge network

    ```
    $ docker network create dcm4chee_default
    ```

2. ##### Start OpenLDAP Server as described in [Run minimum set of archive services on a single host](Run-minimum-set-of-archive-services-on-a-single-host#start-openldap-server).

3. ##### Start Keycloak Authentication Server

    Launch a container providing preconfigured Keycloak Authentication Server into the created network, e.g:
    ```
    $ docker run --network=dcm4chee_default --name keycloak \
               -p 8880:8880 \
               -p 8843:8843 \
               -p 8990:8990 \
               -p 8993:8993 \
               -e HTTP_PORT=8880 \
               -e HTTPS_PORT=8843 \
               -e MANAGEMENT_HTTP_PORT=8990 \
               -e MANAGEMENT_HTTPS_PORT=8993 \
               -e KEYCLOAK_WAIT_FOR=ldap:389 \
               -v /etc/localtime:/etc/localtime:ro \
               -v /etc/timezone:/etc/timezone:ro \
               -v /var/local/dcm4chee-arc/keycloak:/opt/keycloak/standalone \
               -d dcm4che/keycloak:16.1.1
    ```

    ```
    -p 8880:8880 \
    -p 8843:8843 \
    -p 8990:8990 \
    -p 8993:8993 \
    ```
    publishes the http (`8880`) and https (`8843`) port of Keycloak and the http (`8990`) and https (`8843`) port of the
    WildFly Administration Console from the container to the host to enable connections from external http(s) clients
    to WildFly.

    That port numbers are set by:
    ```
    -e HTTP_PORT=8880 \
    -e HTTPS_PORT=8843 \
    -e MANAGEMENT_HTTP_PORT=8990 \
    -e MANAGEMENT_HTTPS_PORT=8993 \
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

    By default the https service will use the certificate
    ![](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/cert.png)
    for handling TLS connections. To avoid the security warning of Web Browsers accessing the Keycloak UI or the WildFly
    Administration Console, you have to provide a certificate which _Common Name_ and/or _Subject Alt Name_ matches
    the host name and which is signed by a trusted issuer in a keystore file in [PKCS #12](https://en.wikipedia.org/wiki/PKCS_12)
    or [Java KeyStore (JKS)](https://www.pixelstech.net/article/1409966488-Different-types-of-keystore-in-Java----JKS)
    format, bind mount the file or its containing directory into the container, and refer it by environment variable
    [KEYSTORE](https://github.com/dcm4che-dockerfiles/dcm4chee-arc-psql#keystore).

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
    2017-09-05 12:04:10,980 INFO  [org.jboss.as] (Controller Boot Thread) WFLYSRV0025: Keycloak 3.4.0.Final (WildFly Core 2.0.10.Final) started in 11406ms - Started 450 of 825 services (562 services are lazy, passive or on-demand)
    ```  

4. ##### Start PostgreSQL Server as described in [Run minimum set of archive services on a single host](Run-minimum-set-of-archive-services-on-a-single-host#start-postgresql-server).

5. ##### Start Wildfly with deployed dcm4che Archive 5 application

    Launch a container providing Wildfly with deployed dcm4che Archive 5 application into the created network, e.g:
    ```
    $ docker run --network=dcm4chee_default --name arc \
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
               -e WILDFLY_WAIT_FOR="ldap:389 db:5432" \
               -e AUTH_SERVER_URL=https://<docker-host>:8843/auth \
               -v /etc/localtime:/etc/localtime:ro \
               -v /etc/timezone:/etc/timezone:ro \
               -v /var/local/dcm4chee-arc/wildfly:/opt/wildfly/standalone \
               -d dcm4che/dcm4chee-arc-psql:5.26.0-secure
    ```
    which differs from [Run minimum set of archive services on a single host](Run-minimum-set-of-archive-services-on-a-single-host#start-wildfly-with-deployed-dcm4che-archive-5-application)
    only by
    - `-e AUTH_SERVER_URL=https://<docker-host>:8843/auth` - you have to replace _\<docker-host>_ by the hostname of
      the docker host, which must be resolvable by your DNS server - and
    - `-d dcm4che/dcm4chee-arc-psql:5.26.0-secure` - to select the Docker image for the Archive with secured UI and
      secured RESTful services. If you want to secure the Archive UI without securing the RESTful services use
      `-d dcm4che/dcm4chee-arc-psql:5.26.0-secure-ui` instead.

    If you set the environment variables `REALM_NAME` or `SSL_REQUIRED` for the Keycloak server container, you have to
    set that environment variables also for the Archive container. Otherwise the background out of band REST invocation
    to Keycloak for user authorization will fail.

    If you want to run more than one Archive container, you have to specify different values for environment variable
    `UI_CLIENT_ID` (default: `dcm4chee-arc-ui`), and register each of the Archive UIs in Keycloak.

6. ##### Register the Archive UI as OIDC client in Keycloak

    Sign in with User/Password `root`/`changeit` at the Realm Admin Console of Keycloak at
    `https://<docker-host>:8843/auth/admin/dcm4che/console` - you have to replace _\<docker-host>_ by the hostname of
    the docker host. If you changed the default realm name: `dcm4che` by environment variable `REALM_NAME` for the
    Keycloak and the Archive Container, you also have to replace `dcm4che` by the that value in the URL.

    [Create an OIDC client](https://www.keycloak.org/docs/latest/server_admin/index.html#oidc-clients) with 
    `dcm4chee-arc-ui` - or the value specified by environment variable `UI_CLIENT_ID` for the Archive container -
    as `Client ID` and `https://<docker-host>:8443/dcm4chee-arc/ui2` as `Root URL`.

    If you want to be able to access the Archive UI also at `http://<docker-host>:8080/dcm4chee-arc/ui2`, you have to
    add `http://<docker-host>:8080/dcm4chee-arc/ui2/*` as `Valid Redirect URI` and `http://<docker-host>:8080` as
    `Web Origin` in the client `Settings` tab:
 
    ![](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/keycloak-client-dcm4chee-arc-ui.png)

    Only users with role `user` are permitted to access the Archive UI and RESTful services. Depending on the
    [[UI Permission Configuration]]
    particular UI features are restricted to additional user roles. Users with role `root` - or the value 
    specified by environment variable [SUPER_USER_ROLE](https://github.com/dcm4che-dockerfiles/dcm4chee-arc-psql#super_user_role)
    for the Archive container - have access to all UI features, independent of their other roles and configured UI Permissions.

    Sign out, before verifying that accessing the Archive UI at `http://<docker-host>:8080/dcm4chee-arc/ui2` or
    `https://<docker-host>:8443/dcm4chee-arc/ui2` will redirect you to the Login page of Keycloak. You may
    sign in with User/Password `root`/`changeit`, `admin`/`changeit` or `user`/`changeit`.

    Every user can change her password and other account settings via `Edit Account` in the `Sign-in Tools` in the
    upper right corner of the Archive UI. Users with `realm-management -> view-realm` role mapped to them, also have 
    a link `Admin Realm` to view the Keycloak Realm Admin Console.
    
    Only users with all roles specified by client `realm-management` are permitted to access the Keycloak Administration 
    Console and perform administration changes.

7. ##### Register the WildFly Administration Console as OIDC client in Keycloak

    Access to the [Wildfly Adminstration Console is also protected with Keycloak](https://docs.jboss.org/author/display/WFLY/Protecting%20Wildfly%20Adminstration%20Console%20With%20Keycloak.html).

    You have to create another OIDC client with `wildfly-console` - or the value you specified as `WILDFLY_CONSOLE` for
    the Archive container - as `Client ID` and `https://<docker-host>:9993/console` as `Root URL`.

    Because requests to the http (`9990`) port of the Wildfly Administration Console are redirected to the https (`9993`)
    port, there is **no** need to add also `http://<docker-host>:9990/console` as `Valid Redirect URI` in the client
    `Settings` tab.

    Only users with role `ADMINISTRATOR` are permitted to access the WildFly Administration Console.

    Sign out, before verifying that accessing the WildFly Administration Console at `http://<docker-host>:9990` or
    `https://<docker-host>:9993` will redirect you to the Login page of Keycloak. You may sign in with User/Password
    `root`/`changeit`.

8. ##### (Optional) Change preconfigured users and roles

    There are 3 users configured by default:
    
    Name | Password | Role(s) 
    --- | --- | --- 
    `root` | `changeit` | `user`<br/> `root`<br/> `auditlog`<br/> `ADMINISTRATOR`<br/> all roles specified by client `realm-management` 
    `admin` | `changeit` | `user`<br/> `admin`
    `user` | `changeit`| `user` 
   
    Optionally, add separate users for Keycloak / Wildfly administration to decouple roles / responsibilities of archive 
    `root` user :
   
    Name | Password | Role(s)
    --- | --- | ---
    `wildfly-admin` | `changeit`| `user`<br/> `ADMINISTRATOR`
    `keycloak-admin` | `changeit`| `user`<br/> all roles specified by client `realm-management`

    using scripts :
    - _add-keycloak-admin_
        ````
        $ docker exec ldap add-keycloak-admin keycloak-admin secret
        adding new entry "uid=keycloak-admin,ou=users,dc=dcm4che,dc=org"
        modifying entry "cn=user,ou=users,dc=dcm4che,dc=org"
        modifying entry "cn=create-client,ou=realm-management,dc=dcm4che,dc=org"
        modifying entry "cn=impersonation,ou=realm-management,dc=dcm4che,dc=org"
        modifying entry "cn=manage-authorization,ou=realm-management,dc=dcm4che,dc=org"
        modifying entry "cn=manage-clients,ou=realm-management,dc=dcm4che,dc=org"
        modifying entry "cn=manage-events,ou=realm-management,dc=dcm4che,dc=org"
        modifying entry "cn=manage-identity-providers,ou=realm-management,dc=dcm4che,dc=org"
        modifying entry "cn=manage-realm,ou=realm-management,dc=dcm4che,dc=org"
        modifying entry "cn=manage-users,ou=realm-management,dc=dcm4che,dc=org"
        modifying entry "cn=realm-admin,ou=realm-management,dc=dcm4che,dc=org"
        modifying entry "cn=view-authorization,ou=realm-management,dc=dcm4che,dc=org"
        modifying entry "cn=view-clients,ou=realm-management,dc=dcm4che,dc=org"
        modifying entry "cn=view-events,ou=realm-management,dc=dcm4che,dc=org"
        modifying entry "cn=view-identity-providers,ou=realm-management,dc=dcm4che,dc=org"
        modifying entry "cn=view-realm,ou=realm-management,dc=dcm4che,dc=org"
        modifying entry "cn=view-users,ou=realm-management,dc=dcm4che,dc=org"
        modifying entry "cn=query-users,ou=realm-management,dc=dcm4che,dc=org"
        modifying entry "cn=query-groups,ou=realm-management,dc=dcm4che,dc=org"
        modifying entry "cn=query-realms,ou=realm-management,dc=dcm4che,dc=org"
        modifying entry "cn=query-clients,ou=realm-management,dc=dcm4che,dc=org"
        ````
    - _add-wildfly-admin_ 
        ````
        $ docker exec ldap add-wildfly-admin wildfly-admin secret
        adding new entry "uid=wildfly-admin,ou=users,dc=dcm4che,dc=org"
        modifying entry "cn=user,ou=users,dc=dcm4che,dc=org"
        modifying entry "cn=ADMINISTRATOR,ou=users,dc=dcm4che,dc=org"
        ````
    
    By default, `root` user has `ADMINISTRATOR` as well as all roles specified by client `realm-management`:
    
    ![](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/keycloak-realm-management-roles.png)

    to allow full access to the Realm Admin Console of Keycloak and Wildfly Administration Console. If decoupling of 
    management functions is required by your application, log in to Keycloak Admin Console at 
    `https://<docker-host>:8843/auth/admin/dcm4che/console` with `keycloak-admin` user and unassign `ADMINISTRATOR` and 
    `realm-management` client role mappings from `root` user. 
    
    ![](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/keycloak-realm-management-roles-removed.png)
    
    ![](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/keycloak-ADMINISTRATOR-role-removed.png)

    [Synchronize users from LDAP](https://www.keycloak.org/docs/latest/server_admin/index.html#sync-of-ldap-users-to-keycloak)
    by navigating to `User Federation >> Ldap` and clicking the `Synchronize all users` button in the Ldap `Settings` tab:

    ![](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/keycloak-user-federation-ldap.png)

    and [edit, delete or add new users](https://www.keycloak.org/docs/latest/server_admin/index.html#user-management) by
    navigating to `Users`:

    ![](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/keycloak-users.png)

    You may add additional [Realm Roles](https://www.keycloak.org/docs/latest/server_admin/index.html#roles) associated
    with particular [[UI Permission Configuration]]
    and assign them to users to grant them the associated UI Permissions. (Users with role `root` - or the value
    specified by environment variable [SUPER_USER_ROLE](https://github.com/dcm4che-dockerfiles/dcm4chee-arc-psql#super_user_role)
    for the Archive container - have access to all UI features, independent of their other roles and configured UI Permissions.)

9. ##### (Optional) Send CT images to the Archive using [dcm4che/dcm4che-tools](https://github.com/dcm4che-dockerfiles/dcm4che-tools) as described in [Run minimum set of archive services on a single host](Run-minimum-set-of-archive-services-on-a-single-host#optional-send-ct-images-to-the-archive-using-dcm4chedcm4che-tools).

10. ##### You may stop all 4 containers by:
    ```
    $ docker stop ldap keycloak db arc
    ```

    and start all 3 containers again by:

    ```
    $ docker start ldap keycloak db arc
    ```

11. ##### You may delete the stopped containers by
    ```
    $ docker rm -v ldap keycloak db arc
    ```

    You may delete the created bridge network by
    ```
    $ docker network rm dcm4chee_default
    ```

## Use [Docker Compose](https://docs.docker.com/compose)

Alternatively to [Docker Command Line](#use-docker-command-line) one may use
[Docker Compose](https://docs.docker.com/compose/) to take care for starting all 4 containers:

1. ##### Specify the services in a configuration file `docker-compose.yml` (e.g.):
    ```yaml
    version: "3"
    services:
      ldap:
        image: dcm4che/slapd-dcm4chee:2.6.0-26.0
        logging:
          driver: json-file
          options:
            max-size: "10m"
        ports:
          - "389:389"
          - "636:636"
        env_file: docker-compose.env
        volumes:
          - /var/local/dcm4chee-arc/ldap:/var/lib/openldap/openldap-data
          - /var/local/dcm4chee-arc/slapd.d:/etc/openldap/slapd.d
      keycloak:
        image: dcm4che/keycloak:16.1.1
        logging:
          driver: json-file
          options:
            max-size: "10m"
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
          MANAGEMENT_HTTPS_PORT: 8993
          KEYCLOAK_WAIT_FOR: ldap:389
        depends_on:
          - ldap
        volumes:
          - /etc/localtime:/etc/localtime:ro
          - /etc/timezone:/etc/timezone:ro
          - /var/local/dcm4chee-arc/keycloak:/opt/keycloak/standalone
      db:
        image: dcm4che/postgres-dcm4chee:14.2-26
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
        image: dcm4che/dcm4chee-arc-psql:5.26.0-secure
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
    ARCHIVE_HOST=<docker-host>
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

4. ##### Register the Archive UI as OIDC client in Keycloak as described [above](#register-the-archive-ui-as-oidc-client-in-keycloak).

5. ##### Register the WildFly Administration Console as OIDC client in Keycloak as described [above](#register-the-wildfly-adminstration-console-as-oidc-client-in-keycloak).

6. ##### You may stop all 4 containers by:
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
