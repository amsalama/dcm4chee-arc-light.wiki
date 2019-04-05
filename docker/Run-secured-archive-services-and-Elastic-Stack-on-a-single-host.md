###### Secured archive services using [Keycloak](http://www.keycloak.org/) as Authentication Server and storing System and Audit Logs to [Elastic Stack](https://www.elastic.co/products)

[[/images/secured-archive-with-elk-services.png]]

##### Ensure that there is a hostname entry in your DNS server for the docker host.

##### (Optional) Create system groups and users with particular group and user IDs used by the archive services as descripted in [Run secured archive services on a single host](Run-secured-archive-services-on-a-single-host#optional-create-system-groups-and-users-with-particular-group-and-user-ids-used-by-the-archive-services-on-the-host).

##### [System Configuration for Elasticsearch](https://www.elastic.co/guide/en/elasticsearch/reference/current/system-config.html)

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

##### Ensure that Logstash has write access to the docker host directory used to persist the fingerprint of the last audit message

You have to mount the file or parent directory specified by environment variable [HASH_FILE](https://github.com/dcm4che-dockerfiles/logstash-dcm4chee#hashtree_file)
to a volume or host directory to avoid to start a new hash tree on every re-creation of the container. The file
(or parent directory) must be writable by the logstash user of the container (uid=1000). E.g.:

```
$ sudo mkdir -p /var/local/dcm4chee-arc/logstash
$ sudo chown 1000:1000 /var/local/dcm4chee-arc/logstash
```

Continue using [Docker Command Line](#use-docker-commandline) or [Docker Compose](#use-docker-compose) alternatively:

### [Use Docker Command Line](https://docs.docker.com/engine/reference/commandline/cli/)

1. ##### Create an user-defined bridge network

    ```
    $ docker network create dcm4chee_default
    ```

2. ##### Start Elasticsearch

    Launch a container providing Elasticsearch into the created network, e.g:
    ```
    $ docker run --network=dcm4chee_default --name elasticsearch \
               -e ES_JAVA_OPTS="-Xms1024m -Xmx1024m" \
               -e TAKE_FILE_OWNERSHIP=1 \
               -p 9200:9200 \
               -p 9300:9300 \
               -v /etc/localtime:/etc/localtime:ro \
               -v /etc/timezone:/etc/timezone:ro \
               -v /var/local/dcm4chee-arc/elasticsearch:/usr/share/elasticsearch/data \
               -d docker.elastic.co/elasticsearch/elasticsearch-oss:6.4.3
    ```

    `-e ES_JAVA_OPTS="-Xms1024m -Xmx1024m"` sets the [JVM heap size used by Elasticsearch](https://www.elastic.co/guide/en/elasticsearch/reference/master/heap-size.html).

    ```
    -p 9200:9200 \
    -p 9300:9300 \
    ```
    publishes the REST (`9200`) and the node communication (`9300`) port of Elasticsearch from the container to the host
    to enable external applications to access Elasticsearch. It is not required for running the Archive, because the 
    Logstash and the Kibana container connects to Elasticsearch over the created bridge network.

    Bind mount `-v /etc/localtime:/etc/localtime:ro` and `-v /etc/timezone:/etc/timezone:ro` duplicates your
    host timezone inside the container. Otherwise the container timezone is UTC. **Attention:** If there is no
    `/etc/timezone` on your host, you have to create one (e.g.: `$ echo "Europe/Vienna" > /etc/timezone`) before
    launching the container, otherwise the container will not start.
    
    Bind mount `-v /var/local/dcm4chee-arc/elasticsearch:/usr/share/elasticsearch/data` takes care to store the data
    in the specified host directory. It is initialized on first container start-up if it is not already
    present in the specified host directory. That ensures that the data does not get lost on deletion and re-creation
    of the Elasticsearch container.

3. ##### Start Kibana

    Launch a container providing Kibana into the created network, e.g:
    ```
    $ docker run --network=dcm4chee_default --name kibana \
               -v /etc/localtime:/etc/localtime:ro \
               -v /etc/timezone:/etc/timezone:ro \
               -d docker.elastic.co/kibana/kibana-oss:6.4.3
    ```

    You may enable accessing Kibana from any web browser without user authentication publishing the http port of Kibana
    from the container to the host by `-p 5601:5601`.
    
    Otherwise web browsers have to access Kibana via the Keycloak Proxy which provides the User Authentication against
    Keycloak and which forwards HTTP requests from authorized users to Kibana over the created bridge network.

    Bind mount `-v /etc/localtime:/etc/localtime:ro` and `-v /etc/timezone:/etc/timezone:ro` duplicates your
    host timezone inside the container. Otherwise the container timezone is UTC. **Attention:** If there is no
    `/etc/timezone` on your host, you have to create one (e.g.: `$ echo "Europe/Vienna" > /etc/timezone`) before
    launching the container, otherwise the container will not start.

4. ##### Start Logstash

    Launch a container providing Logstash into the created network, e.g:
    ```
    $ docker run --network=dcm4chee_default --name logstash \
               -p 12201:12201/udp \
               -p 8514:8514/udp \
               -p 8514:8514 \
               -v /etc/localtime:/etc/localtime:ro \
               -v /etc/timezone:/etc/timezone:ro \
               -v /var/local/dcm4chee-arc/logstash:/usr/share/logstash/data \
               -d dcm4che/logstash-dcm4chee:6.4.3-8
    ```

    ```
    -p 12201:12201/udp \
    -p 8514:8514/udp \
    -p 8514:8514 \
    ```
    publishes the configured GELF Logger (`12201`) and Syslog (`8514`) port of Logstash from the container to the host
    to enable external applications to also connect to those ports. Publishing the GELF Logger port is also required
    if other containers have configured the [GELF Logging Driver](https://docs.docker.com/engine/admin/logging/gelf/)
    to log to Logstash. Keycloak and the Archive application connects to Logstash over the created bridge network,
    so they do not rely on that the ports are published to the docker host.

    Bind mount `-v /etc/localtime:/etc/localtime:ro` and `-v /etc/timezone:/etc/timezone:ro` duplicates your
    host timezone inside the container. Otherwise the container timezone is UTC. **Attention:** If there is no
    `/etc/timezone` on your host, you have to create one (e.g.: `$ echo "Europe/Vienna" > /etc/timezone`) before
    launching the container, otherwise the container will not start.

    Bind mount `/var/local/dcm4chee-arc/logstash:/usr/share/logstash/data` takes care to store the file with the
    fingerprint of the last audit message - configurable by environment variable [HASH_FILE](https://github.com/dcm4che-dockerfiles/logstash-dcm4chee#hashtree_file)
    with default `/usr/share/logstash/data/filter-hashtree`- outside of the container to avoid to start a new hash tree
    on every re-creation of the container. **Attention:**  The directory must already exist and must be writable by the
    logstash user of the container (uid=1000).

5. ##### Start OpenLDAP Server

    Launch a container providing the LDAP server into the created network, e.g:
    ```
    $ docker run --network=dcm4chee_default --name ldap \
               --log-driver gelf \
               --log-opt gelf-address=udp://<docker-host>:12201 \
               --log-opt tag=slapd \
               -p 389:389 \
               -e SYSLOG_HOST=logstash \
               -e SYSLOG_PORT=8514 \
               -e SYSLOG_PROTOCOL=TLS \
               -v /etc/localtime:/etc/localtime:ro \
               -v /etc/timezone:/etc/timezone:ro \
               -v /var/local/dcm4chee-arc/ldap:/var/lib/ldap \
               -v /var/local/dcm4chee-arc/slapd.d:/etc/ldap/slapd.d \
               -d dcm4che/slapd-dcm4chee:2.4.44-16.0
    ```
    which differs from [Run minimum set of archive services on a single host](Run-minimum-set-of-archive-services-on-a-single-host#start-openldap-server)
    by 
    ```
    --log-driver gelf \
    --log-opt gelf-address=udp://<docker-host>:12201 \
    --log-opt tag=slapd \
    ```
    to configure the [GELF Logging Driver](https://docs.docker.com/engine/admin/logging/gelf/) for the container, and by
    ```
    -e SYSLOG_HOST=logstash \
    -e SYSLOG_PORT=8514 \
    -e SYSLOG_PROTOCOL=TLS \
    ```
    which specifies to emit logs from the LDAP server container and audit logs from the Keycloak and
    Archive application to the Logstash container, using TLS (default: UDP).

6. ##### Start Keycloak Authentication Server

    Launch a container providing preconfigured Keycloak Authentication Server into the created network, e.g:
    ```
    $ docker run --network=dcm4chee_default --name keycloak \
               --log-driver gelf \
               --log-opt gelf-address=udp://<docker-host>:12201 \
               --log-opt tag=keycloak \
               -p 8880:8880 \
               -p 8843:8843 \
               -p 8990:8990 \
               -e HTTP_PORT=8880 \
               -e HTTPS_PORT=8843 \
               -e MANAGEMENT_HTTP_PORT=8990 \
               -e KEYCLOAK_WAIT_FOR="ldap:389 logstash:8514" \
               -v /etc/localtime:/etc/localtime:ro \
               -v /etc/timezone:/etc/timezone:ro \
               -v /var/local/dcm4chee-arc/keycloak:/opt/keycloak/standalone \
               -d dcm4che/keycloak:4.6.0-16.0-logstash
    ```
    which differs from [Run secured archive services on a single host](Run-secured-archive-services-on-a-single-host#start-keycloak-authentication-server)
    by
    ```
    --log-driver gelf \
    --log-opt gelf-address=udp://<docker-host>:12201 \
    --log-opt tag=keycloak \
    ```
    to configure the [GELF Logging Driver](https://docs.docker.com/engine/admin/logging/gelf/) for the container, and by
    - `-e KEYCLOAK_WAIT_FOR="ldap:389 logstash:8514"` - delays the start of Keycloak until OpenLDAP **and Logstash**
      are listening on the specified ports.
    - `-d dcm4che/keycloak:4.6.0-16.0-logstash` - to select the Docker image for Keycloak with pre-configured
      [GELF Logger](http://logging.paluch.biz/examples/wildfly.html) to emit System logs to Logstash.

7. ##### Start Keycloak Proxy Server securing Kibana

    Launch a container providing Keycloak Proxy Server securing Kibana into the created network, e.g:
    ```
    $ docker run --network=dcm4chee_default --name keycloak-proxy \
               --log-driver gelf \
               --log-opt gelf-address=udp://<docker-host>:12201 \
               --log-opt tag=keycloak-proxy \
               -p 8601:8601 \
               -p 8643:8643 \
               -e HTTP_PORT=8601 \
               -e HTTPS_PORT=8643 \
               -e AUTH_SERVER_URL=https://<docker-host>:8843/auth \
               -v /etc/localtime:/etc/localtime:ro \
               -v /etc/timezone:/etc/timezone:ro \
               -d dcm4che/keycloak-proxy:4.6.0-2
    ```

    ```
    --log-driver gelf \
    --log-opt gelf-address=udp://<docker-host>:12201 \
    --log-opt tag=keycloak-proxy \
    ```
    configures the [GELF Logging Driver](https://docs.docker.com/engine/admin/logging/gelf/) for the container.

    ```
    -p 8601:8601 \
    -p 8643:8643 \
    ```
    publishes the http (`8601`) and https (`8643`) port of the Keycloak Proxy from the container to the host to enable
    connections from external http(s) clients to the Keycloak Proxy.

    That port numbers are set by:
    ```
    -e HTTP_PORT=8601 \
    -e HTTPS_PORT=8643 \
     ```
    to avoid collisions with the http(s) ports used by Wildfly with the deployed dcm4che Archive 5 application by default.

    `-e AUTH_SERVER_URL=https://<docker-host>:8843/auth` - you have to replace _\<docker-host>_ by the hostname of
    the docker host, which must be resolvable by your DNS server - specifies Keycloak to redirect requests from not
    logged in users to Keycloak's Login Page.

    For further available environment variables of the Keycloak Proxy container see
    https://github.com/dcm4che-dockerfiles/keycloak-proxy#environment-variables.

    Bind mount `-v /etc/localtime:/etc/localtime:ro` and `-v /etc/timezone:/etc/timezone:ro` duplicates your
    host timezone inside the container. Otherwise the container timezone is UTC. **Attention:** If there is no
    `/etc/timezone` on your host, you have to create one (e.g.: `$ echo "Europe/Vienna" > /etc/timezone`) before
    launching the container, otherwise the container will not start.

8. ##### Start PostgreSQL Server

    Launch a container providing the database server into the created network, e.g:
    ```
    $ docker run --network=dcm4chee_default --name db \
               --log-driver gelf \
               --log-opt gelf-address=udp://<docker-host>:12201 \
               --log-opt tag=postgres \
               -p 5432:5432 \
               -e POSTGRES_DB=pacsdb \
               -e POSTGRES_USER=pacs \
               -e POSTGRES_PASSWORD=pacs \
               -v /etc/localtime:/etc/localtime:ro \
               -v /etc/timezone:/etc/timezone:ro \
               -v /var/local/dcm4chee-arc/db:/var/lib/postgresql/data \
               -d dcm4che/postgres-dcm4chee:11.2-16
    ```

    which differs from [Run secured archive services on a single host](Run-minimum-set-of-archive-services-on-a-single-host#start-postgresql-server)
    by
    ```
    --log-driver gelf \
    --log-opt gelf-address=udp://<docker-host>:12201 \
    --log-opt tag=postgres \
    ```
    to configure the [GELF Logging Driver](https://docs.docker.com/engine/admin/logging/gelf/) for the container.

9. ##### Start Wildfly with deployed dcm4che Archive 5 application

    Launch a container providing Wildfly with deployed dcm4che Archive 5 application into the created network, e.g:
    ```
    $ docker run --network=dcm4chee_default --name arc \
               --log-driver gelf \
               --log-opt gelf-address=udp://<docker-host>:12201 \
               --log-opt tag=dcm4chee-arc \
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
               -v /etc/localtime:/etc/localtime:ro \
               -v /etc/timezone:/etc/timezone:ro \
               -v /var/local/dcm4chee-arc/wildfly:/opt/wildfly/standalone \
               -d dcm4che/dcm4chee-arc-psql:5.16.0-logstash-secure
    ```
    which differs from [Run secured archive services on a single host](Run-secured-archive-services-on-a-single-host#start-wildfly-with-deployed-dcm4che-archive-5-application)
    by
    ```
    --log-driver gelf \
    --log-opt gelf-address=udp://<docker-host>:12201 \
    --log-opt tag=dcm4chee-arc \
    ```
    to configure the [GELF Logging Driver](https://docs.docker.com/engine/admin/logging/gelf/) for the container, and by
    - `-e WILDFLY_WAIT_FOR="ldap:389 db:5432 logstash:8514"` - delays the start of Wildfly until OpenLDAP slapd,
      PostgreSQL **and Logstash** are listening on the specified ports.
    - `-d dcm4che/dcm4chee-arc-psql:5.16.0-logstash-secure` - to select the Docker image for the Archive with
      secured UI and secured RESTful services and pre-configured [GELF Logger](http://logging.paluch.biz/examples/wildfly.html)
      to emit System logs to Logstash.  If you want to secure the Archive UI without securing the RESTful services use
      `-d dcm4che/dcm4chee-arc-psql:5.16.0-logstash-secure-ui` instead.

10. ##### Register the Archive UI as OIDC client in Keycloak as descripted in [Run secured archive services on a single host](Run-secured-archive-services-on-a-single-host#register-the-archive-ui-as-oidc-client-in-keycloak)

11. ##### Register the Keyclock Proxy as OIDC client in Keycloak

    Sign in with User/Password `admin`/`admin` at the Realm Admin Console of Keycloak at
    `https://<docker-host>:8843/auth/admin/dcm4che/console` - you have to replace _\<docker-host>_ by the hostname of
    the docker host. If you changed the default realm name: `dcm4che` by environment variable `REALM_NAME` for the
    Keycloak, the Keycloak Proxy and the Archive Container, you also have to replace `dcm4che` by the that value in
    the URL.

    [Create an OIDC client](http://www.keycloak.org/docs/latest/server_admin/index.html#oidc-clients) with 
    `kibana` - or the value you specified as `CLIENT_ID` for the Keycloak Proxy container - as `Client ID`
    and `https://<docker-host>:8643` as `Root URL`.

    If you want to be able to access Kibana also at `http://<docker-host>:8601`, you have to add
    `http://<docker-host>:8601/*` as `Valid Redirect URI` in the client `Settings` tab:
 
    [[/images/keycloak-client-kibana.png]]

    Sign out, before verifying that accessing Kibana at `http://<docker-host>:8601` or `https://<docker-host>:8643`
    will redirect you to the Log in page of Keycloak. You may sign in with User/Password `admin`/`admin`.

12. ##### You may stop all 8 containers by:

    ```
    $ docker stop elasticsearch kibana logstash ldap keycloak keycloak-proxy db arc
    ```

    and start all 8 containers again by:

    ```
    $ docker start elasticsearch kibana logstash ldap keycloak keycloak-proxy db arc
    ```

13. ##### You may delete the stopped containers by
    ```
    $ docker rm -v elasticsearch kibana logstash ldap keycloak keycloak-proxy db arc
    ```

    You may delete the created bridge network by
    ```
    $ docker network rm dcm4chee_default
    ```

## Use [Docker Compose](https://docs.docker.com/compose)

Alternatively to [Docker Command Line](#use-docker-commandline) one may use
[Docker Compose](https://docs.docker.com/compose/) to take care for starting all 8 containers:

1. ##### Specify the services in a configuration file `docker-compose.yml` (e.g.):
    ```yaml
    version: "3"
    services:
      elasticsearch:
        image: docker.elastic.co/elasticsearch/elasticsearch-oss:6.4.3
        environment:
          ES_JAVA_OPTS: -Xms1024m -Xmx1024m
          TAKE_FILE_OWNERSHIP: 1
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
        image: docker.elastic.co/kibana/kibana-oss:6.4.3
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
        image: dcm4che/logstash-dcm4chee:6.4.3-8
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
          - /var/local/dcm4chee-arc/logstash:/usr/share/logstash/data
      ldap:
        image: dcm4che/slapd-dcm4chee:2.4.44-16.0
        logging:
          driver: gelf
          options:
            gelf-address: "udp://<docker-host>:12201"
            tag: slapd
        ports:
          - "389:389"
        env_file: docker-compose.env
        volumes:
          - /etc/localtime:/etc/localtime:ro
          - /etc/timezone:/etc/timezone:ro
          - /var/local/dcm4chee-arc/ldap:/var/lib/ldap
          - /var/local/dcm4chee-arc/slapd.d:/etc/ldap/slapd.d
      keycloak:
        image: dcm4che/keycloak:4.6.0-16.0-logstash
        logging:
          driver: gelf
          options:
            gelf-address: "udp://<docker-host>:12201"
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
          KEYCLOAK_WAIT_FOR: ldap:389 logstash:8514
        depends_on:
          - ldap
          - logstash
        volumes:
          - /etc/localtime:/etc/localtime:ro
          - /etc/timezone:/etc/timezone:ro
          - /var/local/dcm4chee-arc/keycloak:/opt/keycloak/standalone
      keycloak-proxy:
        image: dcm4che/keycloak-proxy:4.6.0-2
        logging:
          driver: gelf
          options:
            gelf-address: "udp://<docker-host>:12201"
            tag: keycloak-proxy
        ports:
          - "8601:8601"
          - "8643:8643"
        env_file: docker-compose.env
        environment:
          HTTP_PORT: 8601
          HTTPS_PORT: 8643
        depends_on:
          - logstash
          - kibana
          - keycloak
        volumes:
          - /etc/localtime:/etc/localtime:ro
          - /etc/timezone:/etc/timezone:ro
      db:
        image: dcm4che/postgres-dcm4chee:11.2-16
        logging:
          driver: gelf
          options:
            gelf-address: "udp://<docker-host>:12201"
            tag: postgres
        ports:
          - "5432:5432"
        env_file: docker-compose.env
        depends_on:
          - logstash
        volumes:
          - /etc/localtime:/etc/localtime:ro
          - /etc/timezone:/etc/timezone:ro
          - /var/local/dcm4chee-arc/db:/var/lib/postgresql/data
      arc:
        image: dcm4che/dcm4chee-arc-psql:5.16.0-logstash-secure
        logging:
          driver: gelf
          options:
            gelf-address: "udp://<docker-host>:12201"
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
          WILDFLY_WAIT_FOR: ldap:389 db:5432 logstash:8514
        depends_on:
          - ldap
          - keycloak
          - db
          - logstash
        volumes:
          - /etc/localtime:/etc/localtime:ro
          - /etc/timezone:/etc/timezone:ro
          - /var/local/dcm4chee-arc/wildfly:/opt/wildfly/standalone
          - /var/local/dcm4chee-arc/storage:/storage
    ```
    you have to replace _\<docker-host>_ by the hostname of the docker host, which must be resolvable by your DNS server.

2. ##### Specify the environment variables in the referenced file `docker-compose.env` (e.g.):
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
    you have to replace _\<docker-host>_ by the hostname of the docker host, which must be resolvable by your DNS server.

3. ##### Create and start the 8 containers by invoking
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

4. ##### Register the Archive UI as OIDC client in Keycloak as descripted in [Run secured archive services on a single host](Run-secured-archive-services-on-a-single-host#register-the-archive-ui-as-oidc-client-in-keycloak).

5. ##### Register the Keyclock Proxy as OIDC client in Keycloak as descripted [above](#register-the-keyclock-proxy-as-oidc-client-in-keycloak).

6. ##### You may stop all 8 containers by:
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

7. ##### You may stop and delete all 8 containers by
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
