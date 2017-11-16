Refer [Upgrade](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Upgrade) for upgrading Database/LDAP 
and also Wildfly.

1. Before you can start accessing the secured archive, change the version numbers in the names of secure-deployments 
in the keycloak subsystem in the wildfly configuration file as shown below : 

   - If upgrading to version 5.10.2 or newer : 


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

        
   - If upgrading to version 5.10.1 or older :         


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

2. If upgrading to version 5.10.5 or newer, then in the Wildfly configuration file, add following system properties just 
below the list of extensions


        <system-properties>
            <property name="auth-server-url" value="/auth"/>
            <property name="realm-name" value="dcm4che"/>
        </system-properties>
        
  - Also, one needs to change the value of `spec-descriptor-property-replacement` 
      
   change  
    
         <subsystem xmlns="urn:jboss:domain:ee:4.0">
                     <spec-descriptor-property-replacement>false</spec-descriptor-property-replacement>
                     ........
         </subsystem> 

   to 
  
         <subsystem xmlns="urn:jboss:domain:ee:4.0">
                     <spec-descriptor-property-replacement>true</spec-descriptor-property-replacement>
                     ........
         </subsystem>

  - Also, `eventsListener` and its `provider` needs to be changed in the `keycloak-server` subsystem section.
  
   change
   
        <subsystem xmlns="urn:jboss:domain:keycloak-server:1.1">
              <web-context>auth</web-context>
                <providers>
                   <provider>
                      module:org.dcm4che.audit-keycloak
                   </provider>
                </providers>
                ............
                <spi name="eventsListener">
                   <provider name="dcm4che-rest" enabled="true">
                       <properties>
                          <property name="includes" value="[&quot;LOGIN&quot;, &quot;LOGIN_ERROR&quot;, &quot;LOGOUT&quot;, &quot;LOGOUT_ERROR&quot;]"/>
                       </properties>
                    </provider>
                 </spi>
                 ...........
        </subsystem>
        ...........
   
   to
   
        ...........
        <subsystem xmlns="urn:jboss:domain:keycloak-server:1.1">
          <web-context>auth</web-context>
           <providers>
              <provider>
                 module:org.dcm4che.audit-keycloak
              </provider>
           </providers>
           ............
           <spi name="eventsListener">
              <provider name="dcm4che-audit" enabled="true">
                  <properties>
                     <property name="include-events" value="[&quot;LOGIN&quot;, &quot;LOGIN_ERROR&quot;, &quot;LOGOUT&quot;, &quot;LOGOUT_ERROR&quot;]"/>
                  </properties>
               </provider>
            </spi>
            ...........
        </subsystem>
        ...........

Note that one may have just one or more war file names as specified here. 
- It depends on one's application if one had secured only UI or RESTful servcies as well. Refer points 13-14 in [Installation & Configuration](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Installation-and-Configuration).
- Also one may or may not have enabled [Authentication & Logging HTTP proxy to Kibana](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Authentication-and-logging-HTTP-proxy-to-Kibana).

Restart wildfly and access secured archive UI.