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

## Run new version of OpenLDAP Server and PostgreSQL Server
Run new version of OpenLDAP Server and PostgreSQL Server, mounting the same host directories as used with
the previous version, e.g.:
```
$ docker run --network=dcm4chee_default --name ldap \
           -p 389:389 \
           -v /etc/localtime:/etc/localtime:ro \
           -v /etc/timezone:/etc/timezone:ro \
           -v /var/local/dcm4chee-arc/ldap:/var/lib/ldap \
           -v /var/local/dcm4chee-arc/slapd.d:/etc/ldap/slapd.d \
           -d dcm4che/slapd-dcm4chee:2.4.44-17.0

$ docker run --network=dcm4chee_default --name db \
           -p 5432:5432 \
           -e POSTGRES_DB=pacsdb \
           -e POSTGRES_USER=pacs \
           -e POSTGRES_PASSWORD=pacs \
           -v /etc/localtime:/etc/localtime:ro \
           -v /etc/timezone:/etc/timezone:ro \
           -v /var/local/dcm4chee-arc/db:/var/lib/postgresql/data \
           -d dcm4che/postgres-dcm4chee:11.2-17
```
If using [Docker Compose](https://docs.docker.com/compose/) adjust the version tags of the images
in `docker-compose.yaml` accordingly, before starting the OpenLDAP Server and PostgreSQL Server by
```console
$ docker-compose -p dcm4chee-arc up -d ldap db
Creating network "dcm4cheearc_default" with the default driver
Creating dcm4cheearc_db_1   ... done
Creating dcm4cheearc_ldap_1 ... done
```

## Update LDAP schema and configuration data
Optionally backup configuration into a LDIF file, by
```console
$ docker exec slapd-container-name export-data > config_backup.ldif
```

### Update LDAP schema
```console
$ docker exec slapd-container-name update-schema
modifying entry "cn={4}dicom,cn=schema,cn=config"
modifying entry "cn={7}dcm4chee-archive-ui,cn=schema,cn=config"
modifying entry "cn={6}dcm4chee-archive,cn=schema,cn=config"
modifying entry "cn={5}dcm4che,cn=schema,cn=config"
modifying entry "cn={6}dcm4chee-archive,cn=schema,cn=config"
modifying entry "cn={7}dcm4chee-archive-ui,cn=schema,cn=config"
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
should be sufficient. To update from an older version than the most-recent previous version, e.g. from 5.15.0 to 5.17.0,
apply the update scripts for the previous versions, e.g.:
```
$ docker exec slapd-container-name update-data 5.15.1
$ docker exec slapd-container-name update-data 5.16.0
$ docker exec slapd-container-name update-data 5.16.1
$ docker exec slapd-container-name update-data 5.16.2
```
before one can update the LDAP configuration the current version by:
```console
$ docker exec slapd-container-name update-data 5.17.0
modifying entry "dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org"
:
```
If one made structural changes to the provided default configuration, then adjust the provided LDIF files -
extracting them from the container:
```
$ docker cp slapd-container-name:/etc/ldap/data /tmp
$ ls -1 /tmp/data/update*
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
/tmp/data/update-config-5.13.0.ldif
/tmp/data/update-config-5.13.1.ldif
/tmp/data/update-config-5.13.2.ldif
/tmp/data/update-config-5.13.3.ldif
/tmp/data/update-config-5.14.0.ldif
/tmp/data/update-config-5.14.1.ldif
/tmp/data/update-config-5.15.0.ldif
/tmp/data/update-config-5.15.1.ldif
/tmp/data/update-config-5.16.0.ldif
/tmp/data/update-config-5.16.1.ldif
/tmp/data/update-config-5.16.2.ldif
/tmp/data/update-config-5.17.0.ldif
```
according to one's changes, before applying them oneself. E.g:
```console
$ docker exec -i slapd-container-name su -c 'ldapmodify -xw ${LDAP_CONFIGPASS} -D cn=admin,${LDAP_BASE_DN}' < /tmp/data/update-config-5.16.2.ldif'
modifying entry "dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org"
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

## Update PostgreSQL
Not needed for upgrading from a version which differs only in the third component of the version number
(e.g. from 5.16.0 to 5.16.2).

Optionally backup database into a text file, by
```
$ docker exec postgres-container-name dump > db_backup.sql
```
To update from an older version than the most-recent previous version, e.g. from 5.13.x to 5.17.x, one has to
apply the update scripts for the previous versions, e.g.:
```
$ docker exec postgres-container-name update-schema 5.14
$ docker exec postgres-container-name update-schema 5.15
$ docker exec postgres-container-name update-schema 5.16
```
before one can update PostgreSQL to the current version by:
```
$ docker exec postgres-container-name update-schema 5.17
ALTER TABLE
:
```

You can minimize the downtime of the archive for the DB update, by performing the update of the DB schema into 3 steps:

The first:
```
$ docker exec postgres-container-name update-schema 5.17-1
```
can be already be applied on the running previous archive version.

You have to stop the archive, before applying the second step:
```
$ docker exec postgres-container-name update-schema 5.17-2
```

You can already start the new version of the archive, before applying the third step:
```
$ docker exec postgres-container-name update-schema 5.17-3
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
           -p 2575:2575 \
           -e POSTGRES_DB=pacsdb \
           -e POSTGRES_USER=pacs \
           -e POSTGRES_PASSWORD=pacs \
           -e WILDFLY_WAIT_FOR="ldap:389 db:5432" \
           -v /etc/localtime:/etc/localtime:ro \
           -v /etc/timezone:/etc/timezone:ro \
           -v /var/local/dcm4chee-arc/wildfly:/opt/wildfly/standalone \
           -d dcm4che/dcm4chee-arc-psql:5.17.0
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
$ docker rmi dcm4che/slapd-dcm4chee:2.4.44-16.2 dcm4che/dcm4chee-arc-psql:5.16.2 dcm4che/postgres-dcm4chee:11.2-16
Untagged: dcm4che/slapd-dcm4chee:2.4.44-16.2
Untagged: dcm4che/slapd-dcm4chee@sha256:6d5fa9c63537e46d6f469fcac84cc3936fc587b66850a9e9605c6bd106fcc56d
Deleted: sha256:85f85d46c18c54af5f74b9c08137f80046ea767c9603ab4b024365dba31fdc88
Deleted: sha256:024183f4e2fb9832877a7519c91be6f0a2826302f0230099c3e7ad18378a05f0
Deleted: sha256:d76157902348548f94ce873f6352ea79283a6a6a31ac9e4b45c8fc4f0f07cd04
Deleted: sha256:97a3675ced9eb12f9bf1bd6fc24639d8ff52e51fa39e836dedd9d7a1e9f558f5
Deleted: sha256:194220bb0ab75a872c08801d6fd7cb01b3d600ffc381478704fde83400a2f2d3
Deleted: sha256:b9d49373bc581afa75b4f1c64e3b30372569727c68d9658e46cb8a02c11c9bf8
Deleted: sha256:ff8f5d95fd47b15ce7026f9bd3925f80a633736b16446dd4951132c55ccee2c0
Deleted: sha256:42dec31db0cff8b952c20f17d4ed929843882f07483bee4ad17c6394179ed3fb
Deleted: sha256:e8426cac8ceeb7913e48cb5d75b84a35edd5127cc14ae2ef488bbeaa8d19465e
Deleted: sha256:2a136c63ded0764d54b97ba9bc7b7d5a1001b1250aafc50647a36d03e5f41814
Untagged: dcm4che/dcm4chee-arc-psql:5.16.2
Untagged: dcm4che/dcm4chee-arc-psql@sha256:7c23bed738f2c2d242c0922471634b75b7e88cac3bc93ecf05fb2878e0560797
Deleted: sha256:49ba06ecc7a10e10222c5436659df4360e0f09b04bb2fba393a13c2a7ff373f7
Deleted: sha256:a5d64051bbe2e8959c9e19897cff23b9d5e25a0ca94ad8a2fa4e097f9d4abeab
Deleted: sha256:d2db27f0595c1a85dd55634629e3c6a8644904071bc2ba21de686ed03e5d2761
Untagged: dcm4che/postgres-dcm4chee:11.2-16
Untagged: dcm4che/postgres-dcm4chee@sha256:fab1d08c926dc78de6fb3150006d8cbcf2da77dd5eae50616f52690838e72620
```