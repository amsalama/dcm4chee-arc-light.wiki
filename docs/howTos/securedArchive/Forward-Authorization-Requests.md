## Overview

[Archive secured with Keycloak](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Secure-Archive-UI-and-RESTful-Services-using-Keycloak) 
can be used to forward the authorization requests to other identity providers for authorizing user requests. 
[Keycloak as an Identity Broker](http://www.keycloak.org/docs/3.1/server_admin/topics/identity-broker.html) 
supports various Social Login sites as Identity Providers and also supports Identity Provider following protocols SAML v2.0, 
OpenID Connect v1.0 or OAuth v2.0. 
As per the [Internet User Authorization](http://www.ihe.net/uploadedFiles/Documents/ITI/IHE_ITI_Suppl_IUA.pdf) profile, 
the secured archive currently supports Authorization Client and Resource Server as one entity. Future versions of archive 
shall eventually support these 2 actors as separate entities.

As per one's needs, one may choose to authenticate users via different [Social Logins](http://www.keycloak.org/docs/3.1/server_admin/topics/identity-broker/social-login.html).
- [[Google as Identity Provider]]

To explain forwarding of authorization requests to an identity provider supporting protocol OpenID Connect, we use a 
separate standalone keycloak system. 
- [[Standalone Keycloak as Identity Provider]]  