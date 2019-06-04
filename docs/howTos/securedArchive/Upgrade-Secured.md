Upgrade [Database](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Upgrade#update-database-schema), 
and [LDAP](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Upgrade#update-ldap-schema).
In addition to upgrading [Wildfly](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Upgrade#update-wildfly-deployment) 
below upgrade also needs to be done for secured archive.

NOTE : _**If upgrading from 5.16.0 (or older) to 5.16.1 (or newer), complete [new setup](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Secure-Archive-UI-and-RESTful-Services-using-Keycloak) 
of Wildfly is required. QueryDSL JBoss module is no longer supported.**_


Refer below configuration **Only if upgrading archive upto versions 5.16.0 or older OR if upgrading to 5.16.2 or newer**

## Wildfly Configuration

- Start WildFly in standalone mode with the correct configuration file:
    ````
    > $WILDFLY_HOME/bin/standalone.sh -c dcm4chee-arc.xml [UNIX]
    > %WILDFLY_HOME%\bin\standalone.bat -c dcm4chee-arc.xml [Windows]
    ````
- Depending on whether you have [Secured UI and Unsecured RESTful services](#Secured-UI-and-Unsecured-RESTful-services) or 
you have [Secured UI and Secured RESTful services](#Secured-UI-and-Secured-RESTful-services), follow either one of them 
to upgrade your installation. 
- Restart archive and access new secured archive.

### Secured UI and Unsecured RESTful services

- Undeploy old secure-ui archive and remove the old version secure-deployment from Keycloak Server subsystem using JBoss CLI.
    ````
    > $WILDFLY_HOME/bin/jboss-cli.sh -c [UNIX]
    > %WILDFLY_HOME%\bin\jboss-cli.bat -c [Windows]
    [standalone@localhost:9990 /] undeploy dcm4chee-arc-ear-5.x.x-psql-secure-ui.ear
    [standalone@localhost:9990 /] /subsystem=keycloak/secure-deployment=dcm4chee-arc-ui2-5.x.x-secure.war:remove()
    ````
  _**Note here that `5.x.x` should be replaced with the old archive version that was deployed.**_
- Restart the archive and deploy the new secure-ui archive. Also add new version secure-deployment from Keycloak Server 
subsystem using JBoss CLI.
    ````
    > $WILDFLY_HOME/bin/jboss-cli.sh -c [UNIX]
    > %WILDFLY_HOME%\bin\jboss-cli.bat -c [Windows]
    [standalone@localhost:9990 /] deploy $DCM4CHEE_ARC/deploy/dcm4chee-arc-ear-5.x.x-psql-secure-ui.ear
    [standalone@localhost:9990 /] /subsystem=keycloak/secure-deployment=dcm4chee-arc-ui2-5.x.x-secure.war/:add(realm=dcm4che,resource=dcm4chee-arc-ui,auth-server-url=http://<host>:8880/auth,ssl-required=external,public-client=true)
    ````
  _**Note here that `5.x.x` should be replaced with the new archive version that needs to be deployed.**_ Also replace 
  `<host>` with the hostname where your Keycloak Standalone Server is running. Note that port `8880` should be changed 
  if you used a different port while configuring [Keycloak Standalone Server](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Secure-Archive-UI-and-RESTful-Services-using-Keycloak#Keycloak-Standalone-Server-Configuration), 
  (see third point).
  
### Secured UI and Secured RESTful services

- Undeploy old secure archive and remove the old version secure-deployment from Keycloak Server subsystem using JBoss CLI.
    ````
    > $WILDFLY_HOME/bin/jboss-cli.sh -c [UNIX]
    > %WILDFLY_HOME%\bin\jboss-cli.bat -c [Windows]
    [standalone@localhost:9990 /] undeploy dcm4chee-arc-ear-5.x.x-psql-secure.ear
    [standalone@localhost:9990 /] /subsystem=keycloak/secure-deployment=dcm4chee-arc-ui2-5.x.x-secure.war:remove()
    [standalone@localhost:9990 /] /subsystem=keycloak/secure-deployment=dcm4chee-arc-war-5.x.x-secure.war:remove()
    ````
  _**Note here that `5.x.x` should be replaced with the old archive version that was deployed.**_
- Restart the archive and deploy new secure archive. Also add new version secure-deployment from Keycloak Server 
subsystem using JBoss CLI.
    ````
    > $WILDFLY_HOME/bin/jboss-cli.sh -c [UNIX]
    > %WILDFLY_HOME%\bin\jboss-cli.bat -c [Windows]
    [standalone@localhost:9990 /] deploy $DCM4CHEE_ARC/deploy/dcm4chee-arc-ear-5.x.x-psql-secure.ear
    [standalone@localhost:9990 /] /subsystem=keycloak/secure-deployment=dcm4chee-arc-ui2-5.x.x-secure.war/:add(realm=dcm4che,resource=dcm4chee-arc-ui,auth-server-url=http://<host>:8880/auth,ssl-required=external,public-client=true)
    [standalone@localhost:9990 /] /subsystem=keycloak/secure-deployment=dcm4chee-arc-war-5.x.x-secure.war/:add(realm=dcm4che,resource=dcm4chee-arc-rs,auth-server-url=http://<host>:8880/auth,ssl-required=external,bearer-only=true)
    ````
  _**Note here that `5.x.x` should be replaced with the new archive version that needs to be deployed.**_ Also replace 
  `<host>` with the hostname where your Keycloak Standalone Server is running. Note that port `8880` should be changed 
  if you used a different port while configuring [Keycloak Standalone Server](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Secure-Archive-UI-and-RESTful-Services-using-Keycloak#Keycloak-Standalone-Server-Configuration), 
  (see third point).