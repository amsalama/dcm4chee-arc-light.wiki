## Stop and remove containers with previous version
```console
$ docker stop ldap db arc
ldap
db
arc
```
```console
$ docker rm -v ldap db arc
ldap
db
arc
```
or using [Docker Composite](https://docs.docker.com/compose/)
```console
$ docker-compose -p dcm4chee-arc down
Stopping dcm4cheearc_arc_1  ... done
Stopping dcm4cheearc_db_1   ... done
Stopping dcm4cheearc_ldap_1 ... done
Removing dcm4cheearc_arc_1  ... done
Removing dcm4cheearc_db_1   ... done
Removing dcm4cheearc_ldap_1 ... done
Removing network dcm4cheearc_default
```

## Remove previous Wildfly configuration and deployment
Remove or rename the directory, which was mapped to `/opt/wildfly/standalone`, e.g.:
```
$ sudo mv /var/local/dcm4chee-arc/wildfly /tmp
```

## Update LDAP schema and configuration data

### Backup LDAP configuration data (required for upgrading from 2.4.44-Y.Y versions)
Export the configuration running the previous version:
```
$ mkdir /tmp/backup
$ docker run --name prev-ldap --rm -d \
   -e LDAP_ROOTPASS=secret \
   -e LDAP_CONFIGPASS=secret \
   -v /var/local/dcm4chee-arc/ldap:/var/lib/ldap \
   -v /var/local/dcm4chee-arc/slapd.d:/etc/ldap/slapd.d \
   dcm4che/slapd-dcm4chee:2.6.0-25.0
$ docker exec prev-ldap export-data > /tmp/backup/data.ldif
$ docker exec prev-ldap export-users > /tmp/backup/users.ldif
$ docker exec prev-ldap export-realm-management > /tmp/backup/realm-management.ldif # Note 1
$ docker stop prev-ldap
```
_Note 1:_
Caused by a typo, you have to invoke
```
$ docker exec prev-ldap export-realm-managment > /tmp/backup/realm-management.ldif
```
on exporting from 2.4.44-Y.Y versions!

### Restore LDAP configuration data from backup (required for upgrading from 2.4.44-Y.Y versions)
Purge the host directories containing the LDAP database and the OpenLDAP server configuration of previous version. E.g.:
```console
$ sudo rm -r /var/local/dcm4chee-arc/ldap
$ sudo rm -r /var/local/dcm4chee-arc/slapd.d
```

Run the new version with skipping the initial configuration and passing the export configuration for initial import.
(Be aware of the changed path of the data and configuration directory inside of the container between 2.4.44-Y.Y and 2.4.50-Y.Y!)
```console
$ docker run --rm \
   -e LDAP_ROOTPASS=secret \
   -e LDAP_CONFIGPASS=secret \
   -e SKIP_INIT_CONFIG=true \
   -e IMPORT_LDIF="/backup/data.ldif /backup/users.ldif /backup/realm-management.ldif" \
   -v /tmp/backup:/backup \
   -v /var/local/dcm4chee-arc/ldap:/var/lib/openldap/openldap-data \
   -v /var/local/dcm4chee-arc/slapd.d:/etc/openldap/slapd.d \
   dcm4che/slapd-dcm4chee:2.6.0-25.0
61b9e137.284bc0fe 0x7f727804cb48 @(#) $OpenLDAP: slapd 2.6.0 (Nov  2 2021 23:35:51) $
	openldap
61b9e137.2a6efdf5 0x7f727804cb48 slapd starting
adding new entry "cn=dicom,cn=schema,cn=config"
adding new entry "cn=dcm4che,cn=schema,cn=config"
adding new entry "cn=dcm4chee-archive,cn=schema,cn=config"
:
adding new entry "cn=query-realms,ou=realm-management,dc=dcm4che,dc=org"
adding new entry "cn=query-clients,ou=realm-management,dc=dcm4che,dc=org"
```

Stop the container by `CTRL+C`.

### Run new version of OpenLDAP Server
Run new version of OpenLDAP Server, mounting the same host directories as used with
the previous version. Take care to pass the hostname or IP address of the Archive by
Environment Variable [ARCHIVE_HOST](https://github.com/dcm4che-dockerfiles/slapd-dcm4chee#archive_host),
which is required for the new Study page, which depends on configured [Web Applications](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/webApplication.html),
referring `http(s)` [Network Connections](https://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/networkConnection.html),
which _Hostname_ must match the actual hostname or IP address of the Archive and not `localhost`!
E.g.:
```
$ docker run --network=dcm4chee_default --name ldap \
           -p 389:389 \
           -e ARCHIVE_HOST=<archive-host> \
           -v /etc/localtime:/etc/localtime:ro \
           -v /etc/timezone:/etc/timezone:ro \
           -v /var/local/dcm4chee-arc/ldap:/var/lib/openldap/openldap-data \
           -v /var/local/dcm4chee-arc/slapd.d:/etc/openldap/slapd.d \
           -d dcm4che/slapd-dcm4chee:2.6.0-25.0
```
If using [Docker Compose](https://docs.docker.com/compose/) adjust the version tags of the images
in `docker-compose.yaml` accordingly, before starting the OpenLDAP Server and PostgreSQL Server by
```console
$ docker-compose -p dcm4chee-arc up -d ldap
Creating network "dcm4cheearc_default" with the default driver
Creating dcm4cheearc_ldap_1 ... done
```

### Update LDAP schema (not necessary, if the [LDAP configuration data was restored from backup](#restore-ldap-configuration-data-from-backup-required-for-upgrading-from-2444-yy-versions))
```console
$ docker exec slapd-container-name update-schema
modifying entry "cn={4}dicom,cn=schema,cn=config"
modifying entry "cn={6}dcm4chee-archive,cn=schema,cn=config"
modifying entry "cn={5}dcm4che,cn=schema,cn=config"
modifying entry "cn={6}dcm4chee-archive,cn=schema,cn=config"
modifying entry "cn={7}dcm4chee-archive-ui,cn=schema,cn=config"
```

### Update LDAP configuration

If one did not make structural changes to the provided default configuration - e.g. by adding/removing
Network Application Entities or by configuring multiple Archive devices - then applying the provided update scripts
should be sufficient. To update from an older version than the most-recent previous version, e.g. from 5.23.3 to 5.25.0,
apply the update scripts for the previous versions, e.g.:
```
$ docker exec slapd-container-name update-data 5.24.0
$ docker exec slapd-container-name update-data 5.24.1
$ docker exec slapd-container-name update-data 5.24.2
```
before one can update the LDAP configuration the current version by:
```console
$ docker exec slapd-container-name update-data 5.25.0
adding entry "cn=dicom-tls,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org"
:
```

Since v5.6.0, user names and passwords for the secured version are stored in LDAP. For upgrading from
previous versions than v5.6.0 one may import default user/passwords `user/user` and `admin/admin` by

```console
$ docker exec slapd-container-name init-users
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
$ docker exec slapd-container-name init-realm-management
adding new entry "ou=realm-management,dc=dcm4che,dc=org"
adding new entry "cn=create-client,ou=realm-management,dc=dcm4che,dc=org"
adding new entry "cn=impersonation,ou=realm-management,dc=dcm4che,dc=org"
adding new entry "cn=manage-authorization,ou=realm-management,dc=dcm4che,dc=org"
:
```

Since v5.9.0, [role auditlog](https://github.com/dcm4che/dcm4chee-arc-light/issues/534) is assigned
to the `admin` user. For upgrading from previous versions than v5.9.0 one may assign this role by

```console
$ docker exec slapd-container-name init-auditlog-group
adding new entry "cn=auditlog,ou=users,dc=dcm4che,dc=org"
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

Before v5.10.4, [any configuration change of the archive using the UI prevents further emission of Audit messages](https://github.com/dcm4che/dcm4chee-arc-light/issues/783)
caused by the insert of an universal Audit Suppress Criteria to existing Audit Loggers of the Archive Device.
You may either remove that Audit Suppress Criteria from the Audit Logger(s)
- using the UI in v5.10.4+, or
- remove the Audit Logger child node directly in LDAP by
    ````console
    $ docker exec slapd-container-name fix#783
    deleting entry "cn=cn,cn=Audit Logger,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org"
    ````

In v5.10.5, Keycloak was upgraded to 3.2.1.Final, which Realm Adminstration Console provides additional operations.
When upgrading from before v5.10.5, grant additional realm management permissions for these operations to the `admin`
user by
```console
$ docker exec slapd-container-name add-query-permissions
adding new entry "cn=query-users,ou=realm-management,dc=dcm4che,dc=org"
adding new entry "cn=query-groups,ou=realm-management,dc=dcm4che,dc=org"
adding new entry "cn=query-realms,ou=realm-management,dc=dcm4che,dc=org"
adding new entry "cn=query-clients,ou=realm-management,dc=dcm4che,dc=org"
```

Since v5.13.0, [user permissions are configurable](https://github.com/dcm4che/dcm4chee-arc-light/issues/1206).
For upgrading from previous versions than v5.13.0 one may initiate default permissions by
```
$ docker exec slapd-container-name init-ui-config
```

Since v5.15.0, TLS can be enabled by including `ldaps://` in Docker Environment Variable [LDAP_URLS](https://github.com/dcm4che-dockerfiles/slapd-dcm4chee#ldap_urls).
For upgrading from previous versions than v5.15.0 you have to initialize the TLS configuration by

```console
$ docker exec slapd-container-name update-tls
modifying entry "cn=config"
```

**before** you can enable TLS by ENV `LDAP_URLS`.

Starting with Keycloak 12.0.0.Final, Account management is provided by a particular Keycloak client
application, which requires to assign particular `account` client roles to users to permit them to
view/update/delete their own account information. Invoking
```console
$ docker exec slapd-container-name init-account admin user
adding new entry "ou=account,dc=dcm4che,dc=org"
adding new entry "cn=view-profile,ou=account,dc=dcm4che,dc=org"
adding new entry "cn=delete-account,ou=account,dc=dcm4che,dc=org"
adding new entry "manage-account,ou=account,dc=dcm4che,dc=org"
adding new entry "manage-consent,ou=account,dc=dcm4che,dc=org"
```
whereas you may adjust the `admin` and `user`, if you modified the user names from initial setup.

In v5.25.0, the [default value of SUPER_USER_ROLE user role was changed from `admin` to `root`](https://github.com/dcm4che/dcm4chee-arc-light/issues/3475)
and beside previous default users `user` and `admin` a third user `root` associated `SUPER_USER_ROLE` is created by default.
Because user `admin` is associated with `ADMIN_USER_ROLE` (default: `admin`), and no longer with the `SUPER_USER_ROLE`,
the pre-configured user permissions for `ADMIN_USER_ROLE` get actually applied.

When upgrading from before v5.25.0, you may create such `root` user by
```console
$ docker exec slapd-container-name add-root-user <user-name> <password>
```
and you may reset pre-configured user permissions by
```console
$ docker exec slapd-container-name del-ui-config
$ docker exec slapd-container-name init-ui-config
```

## Upgrading PostgreSQL major version
Not needed for upgrading from a PostgreSQL version with equal major version, e.g. from `13.3-24` to `13.5-25`.
s. [PostgreSQL Documentation, Upgrading a PostgreSQL Cluster](https://www.postgresql.org/docs/13/upgrading.html)

## Run new version of PostgreSQL Server
Run new version of PostgreSQL Server, mounting the same host directories as used with
the previous version, e.g.:
```
$ docker run --network=dcm4chee_default --name db \
           -p 5432:5432 \
           -e POSTGRES_DB=pacsdb \
           -e POSTGRES_USER=pacs \
           -e POSTGRES_PASSWORD=pacs \
           -v /etc/localtime:/etc/localtime:ro \
           -v /etc/timezone:/etc/timezone:ro \
           -v /var/local/dcm4chee-arc/db:/var/lib/postgresql/data \
           -d dcm4che/postgres-dcm4chee:14.1-25
```
If using [Docker Compose](https://docs.docker.com/compose/) adjust the version tags of the images
in `docker-compose.yaml` accordingly, before starting the PostgreSQL Server by
```console
$ docker-compose -p dcm4chee-arc up -d db
Creating network "dcm4cheearc_default" with the default driver
Creating dcm4cheearc_db_1   ... done
```

## Update PostgreSQL
Not needed for upgrading from a version which differs only in the third component of the version number (e.g. from 5.24.1 to 5.24.2).

Optionally backup database into a text file, by
```
$ docker exec postgres-container-name dump > db_backup.sql
```
To update from an older version than the most-recent previous version, e.g. from 5.22.x to 5.25.x, one has to
apply the update scripts for the previous versions, e.g.:
```
$ docker exec postgres-container-name update-schema 5.23
$ docker exec postgres-container-name update-schema 5.24
```
before one can update PostgreSQL to the current version by:
```
$ docker exec postgres-container-name update-schema 5.25
ALTER TABLE
:
```

You can minimize the downtime of the archive for the DB update, by performing the update of the DB schema into 3 steps:

The first:
```
$ docker exec postgres-container-name update-schema 5.25-1
```
can be already be applied on the running previous archive version.

You have to stop the archive, before applying the second step:
```
$ docker exec postgres-container-name update-schema 5.25-2
```

You can already start the new version of the archive, before applying the third step:
```
$ docker exec postgres-container-name update-schema 5.25-3
```
As long you did not applied the third step, you may fallback to the previous version of the archive,
without reverting the update of the DB schema by the first and second step.

## Run new version of DCM4CHEE Archive 5

From v5.10.5 onwards, Keycloak is removed from the Archive Docker Images, but is now provided by a separate Docker image
[#916](https://github.com/dcm4che/dcm4chee-arc-light/issues/916). So you have now start it separate from the
Archive as described in [Run secured archive services on a single host](Run-secured-archive-services-on-a-single-host#start-keycloak-authentication-server).

From v5.10.5 onwards, the Audit Record Repository Proxy is removed from the Archive Docker Image, and
[Keycloak Gatekeeper](https://www.keycloak.org/docs/latest/securing_apps/index.html#_keycloak_generic_adapter) is
provided as replacement by a separate Docker image. So you have now start it separate from the Archive as described in
[Run-secured-archive-services-and-Elastic-Stack-on-a-single-host](Run-secured-archive-services-and-Elastic-Stack-on-a-single-host#start-keycloak-proxy-server-securing-kibana).

From v5.16.1 onwards, the Wildfly Administration Console of the secured version of the Archive is also protected by
Keycloak [#1890](https://github.com/dcm4che/dcm4chee-arc-light/issues/1890). So you have to register the WildFly
Administration Console as OIDC client in Keycloak as described in
[Run secured archive services on a single host](Run-secured-archive-services-on-a-single-host#register-the-archive-ui-as-oidc-client-in-keycloak)
and assign the role `ADMINSTRATOR` to users which shall be able to access the Wildfly Administration Console.

From v5.17.0 onwards, [emitting of system logs to Logstash is configurable by environment variables](https://github.com/dcm4che/dcm4chee-arc-light/issues/2007).
There are no longer dedicated Keycloak and Archive Docker Images (with Tag: `VERSION-logstash`) for that.

Run new version of DCM4CHEE Archive 5, mounting the same host directories as used with the previous version, e.g.:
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
           -v /etc/localtime:/etc/localtime:ro \
           -v /etc/timezone:/etc/timezone:ro \
           -v /var/local/dcm4chee-arc/wildfly:/opt/wildfly/standalone \
           -d dcm4che/dcm4chee-arc-psql:5.25.0
```
or using [Docker Composite](https://docs.docker.com/compose/):
```console
$ docker-compose -p dcm4chee-arc up -d arc
dcm4cheearc_ldap_1 is up-to-date
dcm4cheearc_db_1 is up-to-date
Creating dcm4cheearc_arc_1  ... done
```

## (Optional) purge docker images of previous version
```console
$ docker rmi dcm4che/slapd-dcm4chee:2.4.57-24.2 dcm4che/postgres-dcm4chee:13.3-24 dcm4che/dcm4chee-arc-psql:5.24.2
Untagged: dcm4che/slapd-dcm4chee:2.4.57-24.2
Untagged: dcm4che/slapd-dcm4chee@sha256:304daceaa1e69d6d49c970139486aa6d0f1aea9e3d341e2ca2187bdf151687dd
Deleted: sha256:e4160af7ffc10c6ee9240834cdd417e01687933ed1d7984e0f00c434e298c1b5
Deleted: sha256:f9b7c9bd88084188dca6f1318e321f94dc3122315fe66c470699dcbf146b402d
...
Untagged: dcm4che/postgres-dcm4chee:13.3-24
Untagged: dcm4che/postgres-dcm4chee@sha256:62083ed8e9b97e217f429571361cc5561aadc967f5687bdc5ff1d0f704661a46
Deleted: sha256:147a8751664b9118f1b77088bec41c04b84d389d653be880af018b2332f81f8a
Deleted: sha256:3d9b94904537c70d3a3d595b1aa5fa7ee0c5dced867b799b0bc9966c81c483a7
...
Untagged: dcm4che/dcm4chee-arc-psql:5.24.2
Untagged: dcm4che/dcm4chee-arc-psql@sha256:b125642c73cb16a88a2959de7071918946a7dcbfd1c5d3b0845a613820aae46b
Deleted: sha256:c3c29e5bd43c06b811571ecce2fed84247955626f8234f2c04d972f3226b7d0c
Deleted: sha256:8ff9e4c822ba144c8eab32920eb1997855fb942a3f7d1a71a6d5e0845556d89a
...
```
