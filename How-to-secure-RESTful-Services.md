1. Refer the page [[How to secure the Web UI]] points 1-4, 6-7

2. Create a new Client in 'dcm4che' realm

           Client Id : dcm4chee-arc-rest
           Valid Redirect UIs : http://localhost:8080/dcm4chee-arc/aets/*
           Admin URL : http://localhost:8080/dcm4chee-arc/aets/*
           Note down its Secret-Key under the Credentials tab (This will be required in Step 5)

3. In the dcm4chee-arc-war/web.xml add the security configuration as 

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

4. Deploy dcm4chee-arc-war securely to the keycloak subsystem using JBoss CLI

           /subsystem=keycloak/secure-deployment=dcm4chee-arc-war-5.0.0.war/:add(realm=dcm4che,resource=dcm4chee-arc-rest,realm-public-key=<pubic-key>,auth-server-url="http://localhost:8080/auth")

5. Currently the secure-deployment 'credential' attribute can't be added using the above script. An issue has been reported for the same in the Keycloak - JBoss Issue Tracker [[https://issues.jboss.org/browse/KEYCLOAK-2140]]. Hence manually add the credential attribute in secure-deployment as

             <credential name="secret">Secret-Key</credential>