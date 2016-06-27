1. Follow the steps mentioned [[How to secure the Web UI for existing Installation]] points 1-9, 11-12

2. Create a new Client in 'dcm4che' realm

           Client Id : dcm4chee-arc-rs
           Valid Redirect UIs : http://localhost:8080/dcm4chee-arc/aets/*
           Admin URL : http://localhost:8080/dcm4chee-arc/aets/
           Access Type : Confidential
           Note down its Secret-Key under the Credentials tab (This will be required in Step 3)

3. Deploy dcm4chee-arc-war securely to the keycloak subsystem using JBoss CLI. 

           /subsystem=keycloak/secure-deployment=dcm4chee-arc-war-5.x-secure.war/:add(realm=dcm4che,resource=dcm4chee-arc-rs,realm-public-key=<Public-key>,auth-server-url="http://localhost:8080/auth")
           /subsystem=keycloak/secure-deployment=dcm4chee-arc-war-5.x-secure.war/credential=secret:add(value=Secret-Key)
