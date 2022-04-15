Content
- [Overview](#overview)
- [Configuration](#configuration)
- [Tests and Verification](#tests-and-verification)

## Overview

Refer [[Run secured archive services and Elastic Stack on a single host]] prior to securing access to Kibana using 
[OAuth2 Proxy](https://oauth2-proxy.github.io/oauth2-proxy/docs/configuration/overview) which shall allow only authorized 
users to access the audit messages and system logs.

This feature and below configurations is a replacement for Keycloak-Gatekeeper (which is specified in the above link and 
is currently being used to secure access to Kibana).

## Configuration

### Keycloak  

- Create a `Confidential` client in Keycloak and note down its `Secret` which shall be used below in OAuth2 Proxy docker 
configuration.

  ![](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/oauth2proxy-kibana-client.png)
  
  ![](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/confidential-client-secret.png)

  Also, create a `User Realm Role` mapper for it as shown below.
  
  ![](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/userRealmRoleMapper.png)

- Go to the desired user in `Users` which shall be allowed access to Kibana. Add an (dummy) email to the user. 

  ![](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/add-email-to-user.png)


### OAuth2 Proxy

#### Configuring proxy for secured http

````
version: "3"
services:
  kibana-oauth:
    image: dcm4che/oauth2-proxy:6.1.1
    ports:
      - "8743:8743"
    environment:
      OAUTH2_PROXY_HTTPS_ADDRESS: 0.0.0.0:8743
      OAUTH2_PROXY_PROVIDER: keycloak
      OAUTH2_PROXY_SKIP_PROVIDER_BUTTON: "true"
      OAUTH2_PROXY_REQUEST_LOGGING: "true"
      OAUTH2_PROXY_AUTH_LOGGING: "true"
      OAUTH2_PROXY_SCOPE: openid
      OAUTH2_PROXY_UPSTREAMS: "http://kibana:5601"
      OAUTH2_PROXY_LOGIN_URL: "https://<docker-host>:8843/auth/realms/dcm4che/protocol/openid-connect/auth"
      OAUTH2_PROXY_REDEEM_URL: "https://<docker-host>:8843/auth/realms/dcm4che/protocol/openid-connect/token"
      OAUTH2_PROXY_VALIDATE_URL: "https://<docker-host>:8843/auth/realms/dcm4che/protocol/openid-connect/userinfo"
      OAUTH2_PROXY_REDIRECT_URL: "https://<docker-host>:8743/oauth2/callback"
      OAUTH2_PROXY_CLIENT_ID: oauth2proxy-kibana
      OAUTH2_PROXY_CLIENT_SECRET: e95b57fc-ff4e-4ebc-8db3-94650b3fa67d
      OAUTH2_PROXY_EMAIL_DOMAINS: "*"
      OAUTH2_PROXY_SSL_INSECURE_SKIP_VERIFY: "true"
      OAUTH2_PROXY_COOKIE_SECRET: T0F1dGhLaWJhbmFUZXN0cw==
      OAUTH2_PROXY_TLS_CERT_FILE: /etc/certs/cert.pem
      OAUTH2_PROXY_TLS_KEY_FILE: /etc/certs/key.pem
      OAUTH2_PROXY_CUSTOM_TEMPLATES_DIR: /etc/templates
````

#### Configuring proxy for http

````
version: "3"
services:
  kibana-oauth:
    image: dcm4che/oauth2-proxy:6.1.1
    ports:
      - "4180:4180"
    environment:
      OAUTH2_PROXY_HTTP_ADDRESS: 0.0.0.0:4180
      OAUTH2_PROXY_PROVIDER: keycloak
      OAUTH2_PROXY_SKIP_PROVIDER_BUTTON: "true"
      OAUTH2_PROXY_COOKIE_SECURE: "false"
      OAUTH2_PROXY_REQUEST_LOGGING: "true"
      OAUTH2_PROXY_AUTH_LOGGING: "true"
      OAUTH2_PROXY_SCOPE: openid
      OAUTH2_PROXY_UPSTREAMS: "http://kibana:5601"
      OAUTH2_PROXY_LOGIN_URL: "http://<docker-host>:8880/auth/realms/dcm4che/protocol/openid-connect/auth"
      OAUTH2_PROXY_REDEEM_URL: "http://<docker-host>:8880/auth/realms/dcm4che/protocol/openid-connect/token"
      OAUTH2_PROXY_VALIDATE_URL: "http://<docker-host>:8880/auth/realms/dcm4che/protocol/openid-connect/userinfo"
      OAUTH2_PROXY_REDIRECT_URL: "http://<docker-host>:4180/oauth2/callback"
      OAUTH2_PROXY_CLIENT_ID: oauth2proxy-kibana
      OAUTH2_PROXY_CLIENT_SECRET: e95b57fc-ff4e-4ebc-8db3-94650b3fa67d
      OAUTH2_PROXY_EMAIL_DOMAINS: "*"
      OAUTH2_PROXY_COOKIE_SECRET: T0F1dGhLaWJhbmFUZXN0cw==
      OAUTH2_PROXY_CUSTOM_TEMPLATES_DIR: /etc/templates
````

  - `OAUTH2_PROXY_TLS_CERT_FILE` and `OAUTH2_PROXY_TLS_KEY_FILE` specifies path to TLS certificate and private key in 
[Privacy-Enhanced Mail (PEM)](https://en.wikipedia.org/wiki/Privacy-Enhanced_Mail) format to use for TLS support. 
To avoid the security warning of Web Browsers connecting to Kibana via OAuth2 Proxy, replace the certificate provided in 
`/etc/certs/cert.pem` of the docker image:
  ![](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/cert.png)

   by a certificate whose _Common Name_ and/or _Subject Alt Name_ matches the host name and which is signed by a
trusted issuer; bind mount the PEM files with the certificate and corresponding private key and adjust
`OAUTH2_PROXY_TLS_CERT_FILE` and `OAUTH2_PROXY_TLS_KEY_FILE` to refer their paths inside of the container.
  - `OAUTH2_PROXY_PROVIDER` specifies the OAuth provider.
  - `OAUTH2_PROXY_CLIENT_ID` specifies the Client ID used to authenticate to the Keycloak Server.
  - `OAUTH2_PROXY_CLIENT_SECRET` specifies the Client Secret used to authenticate to the Keycloak Authentication Server.
  - `OAUTH2_PROXY_UPSTREAMS` specifies Kibana http URL `http://kibana:5601` as upstream endpoint.
  - `OAUTH2_PROXY_REDIRECT_URL` specifies the redirection URL for the Keycloak Authentication Server callback URL. 
  - `OAUTH2_PROXY_LOGIN_URL` specifies the Authentication endpoint. 
  - `OAUTH2_PROXY_REDEEM_URL` specifies the Token redemption endpoint. 
  - `OAUTH2_PROXY_VALIDATE_URL` specifies the Access token validation endpoint. 
  - `OAUTH2_PROXY_EMAIL_DOMAINS` as `*` specifies to authenticate any email. 
  - `OAUTH2_PROXY_COOKIE_SECRET` specifies the seed string for secure cookies (optionally base64 encoded). 
  - `OAUTH2_PROXY_SCOPE` specifies the OAuth scope specification. 
  - `OAUTH2_PROXY_SSL_INSECURE_SKIP_VERIFY` as `true` skip validation of certificates presented when using HTTPS 
  providers. Alternatively, one may set `OAUTH2_PROXY_PROVIDER_CA_FILES: /etc/certs/cacert.pem` if certificate is to be 
  validated using an authorized CA.
  - `OAUTH2_PROXY_COOKIE_SECURE` environment variable is by default set to `true`. In order to use OAuth2 proxy over 
  http, explicitly set this flag to `false`.
  - `OAUTH2_PROXY_AUTH_LOGGING` and `OAUTH2_PROXY_REQUEST_LOGGING` are optional and may be set to `true` to log 
  authentication attempts and requests (for debugging purposes).
  - `OAUTH2_PROXY_SKIP_PROVIDER_BUTTON` is optional. If set to `true`, it will skip sign-in-page specifying 
  `Sign-on with Keycloak` and directly show the Keycloak login page.
  - `OAUTH2_PROXY_CUSTOM_TEMPLATES_DIR` specifies the custom templates' directory location which contains the customized 
  forbidden error page shown to unauthorized users on authentication. Note : OAuth2 proxy does not yet have a mechanism 
  to only customize one of the templates (i.e. sign_in or error). Hence, if one wants to customize only one, both templates 
  need to be still provided. 

Note : Replace _\<docker-host>_ by the hostname of the docker host, which must be resolvable by your DNS server.
  
## Verification

- Access `https://<docker-host>:8743`. After accepting and proceeding with the certificate security warnings, this should 
redirect to Keycloak login page. Alternatively, if OAuth2 Proxy is configured to be used over http, access `http://<docker-host>:4180`.
- Login with the desired user credentials.
- On successful authentication the Kibana home page is displayed.

  ![](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/kibanaHome.png)