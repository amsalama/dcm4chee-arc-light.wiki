Please refer [Upgrade](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Upgrade) for upgrading Database/LDAP 
and also Wildfly.

Before you can start accessing the secured archive, change the version numbers in the names of secure-deployments 
in the keycloak subsystem in the wildfly configuration file as shown below : 

If upgrading to version 5.10.2 or newer : 

         <subsystem xmlns="urn:jboss:domain:keycloak:1.1">
            <secure-deployment name="dcm4chee-arc-ui2-5.x.old-secure.war">
                ......
            </secure-deployment>
            <secure-deployment name="dcm4chee-arc-war-5.x.old-secure.war">
                ......
            </secure-deployment>
            <secure-deployment name="dcm4chee-arr-proxy-5.x.old-secure.war">
                ......
            </secure-deployment>
        </subsystem>
        
To

         <subsystem xmlns="urn:jboss:domain:keycloak:1.1">
            <secure-deployment name="dcm4chee-arc-ui2-5.x.new-secure.war">
                ......
            </secure-deployment>
            <secure-deployment name="dcm4chee-arc-war-5.x.new-secure.war">
                ......
            </secure-deployment>
            <secure-deployment name="dcm4chee-arr-proxy-5.x.new-secure.war">
                ......
            </secure-deployment>
        </subsystem>

        
If upgrading to version 5.10.1 or older :         

         <subsystem xmlns="urn:jboss:domain:keycloak:1.1">
            <secure-deployment name="dcm4chee-arc-ui-5.x.old-secure.war">
                ......
            </secure-deployment>
            <secure-deployment name="dcm4chee-arc-war-5.x.old-secure.war">
                ......
            </secure-deployment>
            <secure-deployment name="dcm4chee-arr-proxy-5.x.old-secure.war">
                ......
            </secure-deployment>
        </subsystem>

To
       
        <subsystem xmlns="urn:jboss:domain:keycloak:1.1">
            <secure-deployment name="dcm4chee-arc-ui-5.x.new-secure.war">
                ......
            </secure-deployment>
            <secure-deployment name="dcm4chee-arc-war-5.x.new-secure.war">
                ......
            </secure-deployment>
            <secure-deployment name="dcm4chee-arr-proxy-5.x.new-secure.war">
                ......
            </secure-deployment>
        </subsystem>

Note that one may have just one or more war file names as specified here. 
- It depends on one's application if one had secured only UI or RESTful servcies as well. Refer points 12-13 in [Installation & Configuration](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Installation-and-Configuration).
- Also one may or may not have enabled [Authentication & Logging HTTP proxy to Kibana](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Authentication-and-logging-HTTP-proxy-to-Kibana).

Restart wildfly and access secured archive UI.