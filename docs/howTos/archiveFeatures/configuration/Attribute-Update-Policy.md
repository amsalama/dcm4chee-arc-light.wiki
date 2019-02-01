
Behaviour of update policy for already extracted attributes into the DB on Series/Study/Patient level, on receive of 
further instance of the entity. 

Enumerated values : 

- SUPPLEMENT : The attributes will be overwritten. _**Any extra not null attributes will be added**_.

- MERGE : The attributes will be overwritten. _**Any not nulls, shall not be overwritten by nulls**_.

- OVERWRITE : The attributes will be overwritten. _**Any not nulls, shall be overwritten by nulls**_.

- REPLACE : The attributes will be _**completely**_ overwritten.

If not configured, _**the attributes will not be updated**_.