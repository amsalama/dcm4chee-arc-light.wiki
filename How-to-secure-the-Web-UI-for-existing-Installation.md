1. For DCM4CHEE Archive version 5.2.x, download the latest keycloak-overlay-1.9.1.Final and the keycloak-wildfly-adapter-dist-1.9.1.Final zip files from JBoss website and unzip these inside your Wildfly Installation folder.

2. Modify the $WILDFLY_HOME/bin/keycloak-install.cli

           Change
           embed-server --server-config=standalone.xml
           To
           embed-server --server-config=dcm4chee-arc.xml

3. Modify the $WILDFLY_HOME/standalone/configuration/keycloak-server.json

           Change
           "providers": [
                "classpath:${jboss.home.dir}/providers/*"
           ]
           To
           "providers": [
                "classpath:${jboss.home.dir}/providers/*",
		"module:org.dcm4che.audit-keycloak"
           ]

           Add
           "eventsListener": {
              "dcm4che-rest": {
                  "includes": [ "LOGIN", "LOGOUT", "LOGIN_ERROR", "LOGOUT_ERROR" ]
              }
           }

4. Run the below command from $WILDFLY_HOME/bin to add Keycloak to Wildfly server configuration

           jboss-cli.sh --file=keycloak-install.cli

5. Build the dcm4chee-arc-light project using -P secure-ui flag as below

           mvn clean install -P secure-ui

6. Update the DCM4CHE dcm4chee-arc-light libraries as JBoss modules:

           > cd  $WILDFLY_HOME
           > unzip $DCM4CHEE_ARC/jboss-module/dcm4che-jboss-modules-5.x-dcm4chee-arc-light.zip

7. Start the Wildfly server and run the adapter-install.cli using JBoss CLI

8. Login to the keycloak admin and create new admin user 

           http://localhost:8080/auth
           User/Password :  admin/admin

9. Add a new Realm  

           Name : dcm4che
           Note down its Public-Key (This will be required in Step 13)
 
10. Create a new Client 

           Client Id : dcm4chee-arc-ui
           Valid Redirect UIs : http://localhost:8080/dcm4chee-arc/ui/*
           Admin URL : http://localhost:8080/dcm4chee-arc/ui/*
           Note down its Secret-Key under the Credentials tab (This will be required in Step 13)

11. Add a new Role

           Role name : user

12. Add a new User

           Username : testuser
           Under the Role Mappings tab, map the 'user' role to this newly created user. 
           Under the Credentials tab, set the Password for this user.

13. Deploy dcm4chee-arc-ui war securely to the keycloak subsystem using JBoss CLI

           /subsystem=keycloak/secure-deployment=dcm4chee-arc-ui-5.x-secure.war/:add(realm=dcm4che,resource=dcm4chee-arc-ui,realm-public-key=Public-Key,auth-server-url=/auth)
           /subsystem=keycloak/secure-deployment=dcm4chee-arc-ui-5.x-secure.war/credential=secret:add(value=Secret-Key)

