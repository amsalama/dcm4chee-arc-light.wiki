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

  [[/images/oauth2proxy-kibana-client.png]]
  
  [[/images/confidential-client-secret.png]]

  Also, create a `Group Memebership` mapper for it as shown below.
  
  [[/images/groupMapper.png]]

- Create a group in the `Groups` which shall be used later in the OAuth2 Proxy configuration. The user(s) which shall be 
allowed access to Kibana shall join this group as explained in the next step.

  [[/images/adminGroup.png]]

- Go to the desired user in `Users` which shall be allowed access to Kibana. Add an (dummy) email to the user. 

  [[/images/add-email-to-user.png]]
  
  Next, go to its `Groups` tab and enable this user to join the `adminGroup` created in the above point.
  [[/images/join-user-to-adminGroup.png]]

### OAuth2 Proxy

````
version: "3"
services:
  kibana-oauth:
    image: quay.io/oauth2-proxy/oauth2-proxy:v6.1.1-amd64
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
      OAUTH2_PROXY_KEYCLOAK_GROUP: "/adminGroup"
      OAUTH2_PROXY_EMAIL_DOMAINS: "*"
      OAUTH2_PROXY_SSL_INSECURE_SKIP_VERIFY: "true"
      OAUTH2_PROXY_COOKIE_SECRET: OAuthKibanaTests
      OAUTH2_PROXY_TLS_CERT_FILE: /etc/certs/cert.pem
      OAUTH2_PROXY_TLS_KEY_FILE: /etc/certs/key.pem
    volumes:
      - /var/local/dcm4chee-arc/oauth2proxy/certs:/etc/certs
````

  - `OAUTH2_PROXY_TLS_CERT_FILE` and `OAUTH2_PROXY_TLS_KEY_FILE` specifies path to TLS certificate and private key in 
[Privacy-Enhanced Mail (PEM)](https://en.wikipedia.org/wiki/Privacy-Enhanced_Mail) format to use for TLS support. 
To avoid the security warning of Web Browsers connecting to Kibana via OAuth2 Proxy, replace the certificate provided in 
`/etc/certs/cert.pem` of the docker image:
  [[/images/cert.png]]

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
  providers. If this environment variable is not set, then to avoid SSL Handshake errors, one has to ensure that the CA 
  is added to `/etc/ssl/certs/ca-certificates.crt` inside the OAuth2 Proxy container. 
  - `OAUTH2_PROXY_AUTH_LOGGING` and `OAUTH2_PROXY_REQUEST_LOGGING` are optional and may be set to `true` to log 
  authentication attempts and requests (for debugging purposes).
  - `OAUTH2_PROXY_SKIP_PROVIDER_BUTTON` is optional. If set to `true`, it will skip sign-in-page specifying 
  `Sign-on with Keycloak` and directly show the Keycloak login page.

Note : Replace _\<docker-host>_ by the hostname of the docker host, which must be resolvable by your DNS server.
  
## Verification

- Access `http://<docker-host>:8743`. After accepting and proceeding with the certificate security warnings, this should 
redirect to Keycloak login page.
- Login with the desired user credentials.
- On successful authentication the Kibana home page is displayed.

  [[/images/kibanaHome.png]]