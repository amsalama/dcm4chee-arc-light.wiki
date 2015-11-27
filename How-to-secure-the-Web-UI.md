1. Download the latest keycloak-overlay and the keycloak-wildfly-adapter zip files from JBoss website and unzip these inside your Wildfly Installation folder.

2. Start the Wildfly server and then run the CLI scripts keycloak-install.cli and adapter-install.cli using JBoss
CLI

3. Login to the keycloak admin 

           http://localhost:8080/auth/admin
           User/Password :  admin/admin

4. Add a new Realm  

           Name : dcm4che
           Note down its Public-Key (This will be required in Step 9)
 
5. Create a new Client 

           Client Id : dcm4chee-arc-ui
           Valid Redirect UIs : http://localhost:8080/dcm4chee-arc/ui/*
           Admin URL : http://localhost:8080/dcm4chee-arc/ui/*
           Note down its Secret-Key under the Credentials tab (This will be required in Step 10)

6. Add a new Role

           Role name : user

7. Add a new User

           Username : testuser
           Under the Role Mappings tab, map the 'user' role to this newly created user. 
           Under the Credentials tab, set the Password for this user.

8. In the dcm4chee-arc-ui/web.xml add the security configuration as 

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

9. Deploy dcm4chee-arc-ui war securely to the keycloak subsystem using JBoss CLI

           /subsystem=keycloak/secure-deployment=dcm4chee-arc-ui-5.0.0.war/:add(realm=dcm4che,resource=dcm4chee-arc-ui,realm-public-key=<Pubic-Key>,auth-server-url="http://localhost:8080/auth")

10. Currently the secure-deployment 'credential' attribute can't be added using the above script. An issue has been reported for the same in the Keycloak - JBoss Issue Tracker
[[https://issues.jboss.org/browse/KEYCLOAK-2140]].
Hence manually add the credential attribute in secure-deployment as

            <credential name="secret">Secret-Key</credential>
