You may customize the Keycloak Login Page of the provided [Keycloak Docker Image](https://hub.docker.com/repository/docker/dcm4che/keycloak) by replacing

Resource | Path
-- | -- 
[Background image](https://raw.githubusercontent.com/dcm4che-dockerfiles/keycloak/master/themes/keycloak/login/resources/img/bg2.jpg) | `/opt/keycloak/themes/keycloak/login/resources/img/bg2.jpg`
[Logo](https://raw.githubusercontent.com/dcm4che-dockerfiles/keycloak/master/themes/keycloak/login/resources/img/logo.png) | `/opt/keycloak/themes/keycloak/login/resources/img/logo.png`
[Favicon](https://raw.githubusercontent.com/dcm4che-dockerfiles/keycloak/master/themes/keycloak/login/resources/img/favicon.ico) | `/opt/keycloak/themes/keycloak/login/resources/img/favicon.icon`
[CSS](https://github.com/dcm4che-dockerfiles/keycloak/blob/master/themes/keycloak/login/resources/css/login.css) | `/opt/keycloak/themes/keycloak/login/resources/css/login.css`
[Theme Properties](https://github.com/dcm4che-dockerfiles/keycloak/blob/master/themes/keycloak/login/theme.properties) | `/opt/keycloak/themes/keycloak/login/theme.properties`

by host mounts. E.g. by `docker-compose.yaml`:
```yaml
    volumes:
      - /path/to/customized/background/image:/opt/keycloak/themes/keycloak/login/resources/img/bg2.jpg
```
