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

5. Start the Wildfly server and run the adapter-install.cli using JBoss CLI

6. Login to the keycloak admin and create new admin user 

           http://localhost:8080/auth
           User/Password :  admin/admin

7. Add a new Realm  

           Name : dcm4che
           Note down its Public-Key (This will be required in Step 11)
 
8. Create a new Client 

           Client Id : dcm4chee-arc-ui
           Valid Redirect UIs : http://localhost:8080/dcm4chee-arc/ui/*
           Admin URL : http://localhost:8080/dcm4chee-arc/ui/*
           Note down its Secret-Key under the Credentials tab (This will be required in Step 11)

9. Add a new Role

           Role name : user

10. Add a new User

           Username : testuser
           Under the Role Mappings tab, map the 'user' role to this newly created user. 
           Under the Credentials tab, set the Password for this user.

11. In the dcm4chee-arc-ui/web.xml add the security configuration as 

            <security-constraint>
               <web-resource-collection>
                    <web-resource-name>DICOM</web-resource-name>
                    <url-pattern>/*</url-pattern>
               </web-resource-collection>
               <auth-constraint>
                    <role-name>user</role-name>
               </auth-constraint>
            </security-constraint>
            <login-config>
               <auth-method>KEYCLOAK</auth-method>
               <realm-name>dcm4che</realm-name>
            </login-config>
            <security-role>
               <role-name>user</role-name>
            </security-role>

12. Deploy dcm4chee-arc-ui war securely to the keycloak subsystem using JBoss CLI

           /subsystem=keycloak/secure-deployment=dcm4chee-arc-ui-5.x-secure.war/:add(realm=dcm4che,resource=dcm4chee-arc-ui,realm-public-key=Pubic-Key,auth-server-url=/auth)
           /subsystem=keycloak/secure-deployment=dcm4chee-arc-ui-5.x-secure.war/credential=secret:add(value=Secret-Key)

