## Stop and remove containers with previous version
```
> $ docker stop dcm4chee-arc postgres slapd
dcm4chee-arc
postgres
slapd

> $ docker rm -v dcm4chee-arc postgres slapd
dcm4chee-arc
postgres
slapd
```
or using [Docker Composite](https://docs.docker.com/compose/)
```console
> $ docker-compose down
Stopping dcm4cheearcpsql_dcm4chee-arc_1 ... done
Stopping dcm4cheearcpsql_postgres_1 ... done
Stopping dcm4cheearcpsql_slapd_1 ... done
Removing dcm4cheearcpsql_dcm4chee-arc_1 ... done
Removing dcm4cheearcpsql_postgres_1 ... done
Removing dcm4cheearcpsql_slapd_1 ... done
Removing network dcm4cheearcpsql_default
```

## Remove previous Wildfly configuration and deployment
Remove or rename the directory, which was mapped to `/opt/wildfly/standalone`, e.g.:
```
> $ sudo mv /var/local/dcm4chee-arc/wildfly /tmp
```

## Run new version of OpenLDAP Server and PostgreSQL Server
Run new version of OpenLDAP Server and PostgreSQL Server, mounting the same host directories as used with
the previous version, e.g.:
```
> $ docker run --name slapd \
           -p 389:389 \
           -e LDAP_BASE_DN=dc=dcm4che,dc=org \
           -e LDAP_ORGANISATION=dcm4che.org \
           -e LDAP_ROOTPASS=secret \
           -e LDAP_CONFIGPASS=secret \
           -e ARCHIVE_DEVICE_NAME=dcm4chee-arc \
           -e AE_TITLE=DCM4CHEE \
           -e DICOM_HOST=dockerhost \
           -e DICOM_PORT=11112 \
           -e HL7_PORT=2575 \
           -e SYSLOG_HOST=logstash \
           -e SYSLOG_PORT=8512 \
           -e SYSLOG_PROTOCOL=UDP \
           -e STORAGE_DIR=/storage/fs1 \
           -v /var/local/dcm4chee-arc/ldap:/var/lib/ldap \
           -v /var/local/dcm4chee-arc/slapd.d:/etc/ldap/slapd.d \
           -d dcm4che/slapd-dcm4chee:2.4.44-12.0

> $ docker run --name postgres \
           -p 5432:5432 \
           -e POSTGRES_DB=pacsdb \
           -e POSTGRES_USER=pacs\
           -e POSTGRES_PASSWORD=pacs \
           -v /var/local/dcm4chee-arc/db:/var/lib/postgresql/data \
           -d dcm4che/postgres-dcm4chee:10.0-12
````
If using [Docker Composite](https://docs.docker.com/compose/) adjust the version tags of the images
in `docker-compose.yaml` accordingly, before starting the OpenLDAP Server and PostgreSQL Server by
```console
> $ docker-compose up -d slapd postgres
Creating dcm4cheearcpsql_postgres_1
Creating dcm4cheearcpsql_slapd_1

```

## Update LDAP schema and configuration data
Optionally backup configuration into a LDIF file, by
```console
> $ docker exec slapd-container-name export-data > config_backup.ldif
```

### Update LDAP schema
```console
> $ docker exec slapd-container-name update-schema
modifying entry "cn={4}dicom,cn=schema,cn=config"
modifying entry "cn={5}dcm4che,cn=schema,cn=config"
modifying entry "cn={6}dcm4chee-archive,cn=schema,cn=config"
```

Since v5.12.0, there is an extra LDAP schema `dcm4chee-archive-ui` for storing Archive UI specific configuration.
For upgrading from previous versions than v5.12.0, one may add this LDAP schema by
```console
$ docker exec ldap add-archive-ui-schema
adding new entry "cn=dcm4chee-archive-ui,cn=schema,cn=config"
```

### Update LDAP configuration

If one did not make structural changes to the provided default configuration - e.g. by adding/removing
Network Application Entities or by configuring multiple Archive devices - then applying the provided update scripts
should be sufficient. To update from an older version than the most-recent previous version, e.g. from 5.10.4 to 5.11.0,
apply the update scripts for the previous versions, e.g.:
```
> $ docker exec slapd-container-name update-data 5.10.5
> $ docker exec slapd-container-name update-data 5.10.6
> $ docker exec slapd-container-name update-data 5.11.0
```
before one can update the LDAP configuration the current version by:
```console
> $ docker exec slapd-container-name update-data 5.12.0
modifying entry "dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org"
:
```
If one made structural changes to the provided default configuration, then adjust the provided LDIF files -
extracting them from the container:
```
> $ docker cp slapd-container-name:/etc/ldap/data /tmp
> $ ls -1 /tmp/data/update*
/tmp/data/update-config-5.2.0.ldif
/tmp/data/update-config-5.2.1.ldif
/tmp/data/update-config-5.3.0.ldif
/tmp/data/update-config-5.3.1.ldif
/tmp/data/update-config-5.4.0.ldif
/tmp/data/update-config-5.4.1.ldif
/tmp/data/update-config-5.5.0.ldif
/tmp/data/update-config-5.5.1.ldif
/tmp/data/update-config-5.5.2.ldif
/tmp/data/update-config-5.6.0.ldif
/tmp/data/update-config-5.7.0.ldif
/tmp/data/update-config-5.7.1.ldif
/tmp/data/update-config-5.7.2.ldif
/tmp/data/update-config-5.8.0.ldif
/tmp/data/update-config-5.8.1.ldif
/tmp/data/update-config-5.9.0.ldif
/tmp/data/update-config-5.9.2.ldif
/tmp/data/update-config-5.9.3.ldif
/tmp/data/update-config-5.10.0.ldif
/tmp/data/update-config-5.10.1.ldif
/tmp/data/update-config-5.10.2.ldif
/tmp/data/update-config-5.10.3.ldif
/tmp/data/update-config-5.10.4.ldif
/tmp/data/update-config-5.10.5.ldif
/tmp/data/update-config-5.10.6.ldif
/tmp/data/update-config-5.11.0.ldif
/tmp/data/update-config-5.12.0.ldif
```
according to one's changes, before applying them oneself. E.g:
```console
> $ docker exec -i slapd-container-name su -c 'ldapmodify -xw ${LDAP_CONFIGPASS} -D cn=admin,${LDAP_BASE_DN}' < /tmp/data/update-config-5.11.0.ldif'
modifying entry "dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org"
```

In v5.10.2, the configuration which Storage System is used by a particular Archive AE changed:
The LDAP attribute which reference the Storage ID for object storage used by the AE changed from `dcmStorageID` to
`dcmObjectStorageID`, and it's no longer possible to configure a default Storage ID used for object storage on
Device level. The corresponding lines in `update-config-5.10.2.ldif` are
```
dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
changetype: modify
delete: dcmStorageID
-

dn: dicomAETitle=DCM4CHEE,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
changetype: modify
add: dcmObjectStorageID
dcmObjectStorageID: fs1
-
```
If one changed the default Storage ID `fs1`, one may either adjust `update-config-5.10.2.ldif` before applying it oneself,
or apply one's change afterwards again - either directly in LDAP or using the UI.

Since v5.6.0, user names and passwords for the secured version are stored in LDAP. For upgrading from
previous versions than v5.6.0 one may import default user/passwords `user/user` and `admin/admin` by

```console
> $ docker exec slapd-container-name init-users
modifying entry "olcDatabase={1}hdb,cn=config"
adding new entry "ou=users,dc=dcm4che,dc=org"
adding new entry "uid=admin,ou=users,dc=dcm4che,dc=org"
adding new entry "uid=user,ou=users,dc=dcm4che,dc=org"
adding new entry "cn=admin,ou=users,dc=dcm4che,dc=org"
adding new entry "cn=user,ou=users,dc=dcm4che,dc=org"
```

Since v5.8.0, [realm management permissions are granted](https://github.com/dcm4che/dcm4chee-arc-light/issues/494)
to the `admin` user. For upgrading from previous versions than v5.8.0 one may grant these permissions by

```console
> $ docker exec slapd-container-name init-realm-management
adding new entry "ou=realm-management,dc=dcm4che,dc=org"
adding new entry "cn=create-client,ou=realm-management,dc=dcm4che,dc=org"
adding new entry "cn=impersonation,ou=realm-management,dc=dcm4che,dc=org"
adding new entry "cn=manage-authorization,ou=realm-management,dc=dcm4che,dc=org"
:
```

Since v5.9.0, [role auditlog](https://github.com/dcm4che/dcm4chee-arc-light/issues/534) is assigned
to the `admin` user. For upgrading from previous versions than v5.9.0 one may assign this role by

```console
> $ docker exec slapd-container-name init-auditlog-group
adding new entry "cn=auditlog,ou=users,dc=dcm4che,dc=org"
```

Before v5.10.4, [any configuration change of the archive using the UI prevents further emission of Audit messages](https://github.com/dcm4che/dcm4chee-arc-light/issues/783)
caused by the insert of an universal Audit Suppress Criteria to existing Audit Loggers of the Archive Device.
You may either remove that Audit Suppress Criteria from the Audit Logger(s)
- using the UI in v5.10.4+, or
- remove the Audit Logger child node directly in LDAP by
    ````console
    > $ docker exec slapd-container-name fix#783
    deleting entry "cn=cn,cn=Audit Logger,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org"
    ````

In v5.10.5, Keycloak was upgraded to 3.2.1.Final, which Realm Adminstration Console provides additional operations.
When upgrading from before v5.10.5, grant additional realm management permissions for these operations to the `admin`
user by
````console
> $ docker exec slapd-container-name add-query-permissions
adding new entry "cn=query-users,ou=realm-management,dc=dcm4che,dc=org"
adding new entry "cn=query-groups,ou=realm-management,dc=dcm4che,dc=org"
adding new entry "cn=query-realms,ou=realm-management,dc=dcm4che,dc=org"
adding new entry "cn=query-clients,ou=realm-management,dc=dcm4che,dc=org"
````

## Update PostgreSQL
Not needed for upgrading from a version which differs only in the third component of the version number
(e.g. from 5.10.0 to 5.10.6).

Optionally backup database into a text file, by
```
> $ docker exec postgres-container-name su -c 'pg_dump $POSTGRES_DB' postgres > db_backup.sql
```
To update from an older version than the most-recent previous version, e.g. from 5.9.x to 5.12.x, one has to
apply the update scripts for the previous versions, e.g.:
```
> $ docker exec postgres-container-name su -c 'psql $POSTGRES_DB $POSTGRES_USER < /sql/update-5.10-psql.sql'
> $ docker exec postgres-container-name su -c 'psql $POSTGRES_DB $POSTGRES_USER < /sql/update-5.11-psql.sql'
```
before one can update PostgreSQL to the current version by:
```
> $ docker exec postgres-container-name su -c 'psql $POSTGRES_DB $POSTGRES_USER < /sql/update-5.12-psql.sql'
ALTER TABLE
:
```

## Run new version of DCM4CHEE Archive 5

From v5.10.5 onwards, Keycloak is removed from the Archive Docker Images, but is now provided by a separate Docker image
[#916](https://github.com/dcm4che/dcm4chee-arc-light/issues/916). So you have now start it separate from the
Archive as described in [Run all archive services with secured UI on a single host](Run-all-archive-services-with-secured-UI-on-a-single-host#start-keycloak-authentication-server).

From v5.10.5 onwards, the Audit Record Repository Proxy is removed from the Archive Docker Image, and the Keycloak Proxy is
provided as replacement by a separate Docker image [#917](https://github.com/dcm4che/dcm4chee-arc-light/issues/917).
So you have now start it separate from the Archive as described in
[Run-all-archive-services-with-secured-UI-and-storing-System-and-Audit-logs-to-Elastic-Stack-on-a-single-host](Run-all-archive-services-with-secured-UI-and-storing-System-and-Audit-logs-to-Elastic-Stack-on-a-single-host#start-keycloak-proxy-server-securing-kibana).

Run new version of DCM4CHEE Archive 5, mounting the same host directories as used with the previous version, e.g.:
```
> $ docker run --name dcm4chee-arc \
           -p 8080:8080 \
           -p 9990:9990 \
           -p 11112:11112 \
           -p 2575:2575 \
           -e LDAP_BASE_DN=dc=dcm4che,dc=org \
           -e LDAP_ROOTPASS=secret \
           -e LDAP_CONFIGPASS=secret \
           -e ARCHIVE_DEVICE_NAME=dcm4chee-arc \
           -e POSTGRES_DB=pacsdb \
           -e POSTGRES_USER=pacs\
           -e POSTGRES_PASSWORD=pacs \
           -e WILDFLY_ADMIN_USER=admin \
           -e WILDFLY_ADMIN_PASSWORD=admin \
           -e JAVA_OPTS="-Xms64m -Xmx512m -XX:MetaspaceSize=96M -XX:MaxMetaspaceSize=256m -Djava.net.preferIPv4Stack=true -Djboss.modules.system.pkgs=org.jboss.byteman -Djava.awt.headless=true" \
           -e WILDFLY_CHOWN="/opt/wildfly/standalone /storage" \
           -v /var/local/dcm4chee-arc/wildfly:/opt/wildfly/standalone \
           -v /var/local/dcm4chee-arc/storage:/storage \
           --link slapd:ldap \
           --link postgres:db \
           -d dcm4che/dcm4chee-arc-psql:5.12.0-secure-ui
```
or using [Docker Composite](https://docs.docker.com/compose/):
```
> $ docker-compose up -d dcm4chee-arc
Creating dcm4cheearcpsql_dcm4chee-arc_1
```

## (Optional) purge docker images of previous version
```
> $ docker images | grep 11.0
dcm4che/dcm4chee-arc-psql                                   5.11-0                    18de70d7e0e6        5 weeks ago         552 MB
dcm4che/slapd-dcm4chee                                      2.4.44-11.0               ea5e03ffc25b        5 weeks ago         178 MB

> $ docker rmi 18de70d7e0e6 ea5e03ffc25b
Untagged: dcm4che/dcm4chee-arc-psql:5.11.0
Untagged: dcm4che/dcm4chee-arc-psql@sha256:fe32cdaf1e41318d19f90e98a8c699e38eaba45ad66b048f0491f491d52d5688
Deleted: sha256:18de70d7e0e65d48e6b84759a7a951d14ae7f52e6cde18babd7f9204b2f5aec0
Deleted: sha256:febc0170891ac025816697fa18f3f7494bddde65038a4fc746a2d212fa9a259d
Deleted: sha256:dcda48705c697068a3b76c39eb5c0bb0806adf407acd580ff6d4cd5d1ba2386e
:
```