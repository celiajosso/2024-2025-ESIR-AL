
#let title = "Project\nThe ESIR-as-a-Service Startup"
#let course_id = "AL-S7"
#let instructor = "Walter RUDAMETKIN, Paul TEMPLE"
#let due_time = "Due on: 17 November 2024 at 11.59pm"
#set enum(numbering: "a)")

#let prob(body) = {
  block(fill:rgb(250, 255, 250),
   width: 100%,
   inset:8pt,
   radius: 4pt,
   stroke:rgb(31, 199, 31),
   body)
  }

#let to-string(content) = {
  if content.has("text") {
    content.text
  } else if content.has("children") {
    content.children.map(to-string).join("")
  } else if content.has("body") {
    to-string(content.body)
  } else if content == [ ] {
    " "
  }
}

// Initiate the document title, author...
#let assignment_class(title, course_id, professor_name, due_time, body) = {
  set document(title: title)
  set heading(numbering: "1.")
  set page(
    paper:"us-letter", 
    header: locate( 
        loc => if (
            counter(page).at(loc).first()==1) { none } 
        else if (counter(page).at(loc).first()==2) { align(right, 
              [*#course_id: #title*  ]
            ) }
        else { 
          align(right, 
            [*#course_id: #title* ]
          ) 
        }
    ),
    footer: locate(
      loc => {
        if counter(page).at(loc).first() != 1 {
          let page_number = counter(page).at(loc).first()-1
          let total_pages = counter(page).final(loc).last()-1
          align(center)[#page_number/#total_pages]
        }
      }
    )
  )

  align(center, [
    #grid(
      columns: (30%,30%)
  )])
  block(height:25%,fill:none)
  align(center, text(25pt)[
    *#course_id: #title*])
  align(center, text(20pt)[
    #due_time])
  align(center, text(15pt)[_Responsible: #professor_name _])
  block(height:35%,fill:none)
  
  pagebreak(weak: false)

  body
}

#show: assignment_class.with(title, course_id, instructor, due_time)
#set par(justify: true)

#import "@preview/codelst:2.0.0": sourcecode
#import "@preview/algo:0.3.3": algo, i, d, comment, code

#import "@preview/ctheorems:1.1.2": *
#show: thmrules.with(qed-symbol: $square$)
#let theorem = thmbox("theorem", "Théorème", fill: rgb("#EEEEEE"))

#show raw.where(block: false): box.with(
  fill: luma(240),
  inset: (x: 3pt, y: 0pt),
  outset: (y: 3pt),
  radius: 2pt,
)

#show raw.where(block: true): block.with(
  fill: luma(240),
  inset: 10pt,
  radius: 4pt,
) 

#outline(
  title: [Sommaire],
  indent: auto,
  depth: 3,
)
#show link: underline

#pagebreak()
= Introduction

For this work, we are asked to develop and deploy the "ESIR-as-a-Service" project. It has to be designed to provide a digital platform for academic and administrative services. The project's mission is to streamline operations within the ESIR school, to let students, teachers and administration interact easily within multiple services.

Our primary objective is to deliver a reliable software solution that adheres to established development standards and best practices to ensure maintainability, security and usability. To achieve this, the project will follow modern tools and methodologies which will be mentioned below.

The repository for this project is hosted at this #link("https://gitlab.istic.univ-rennes1.fr/cejosso/esir-as-a-service-2024")[GitLab link].

#pagebreak()
= Selected services

Here are the services we selected for the features based on our startup’s requirements.

#table(
  columns: (auto, auto, auto),
  inset: 3pt,

  [*Feature*], [*Chosen Service*], [*Reason*],

  [Note-Taking], 
  [#link("https://www.usememos.com/")[Memos]], 
  [It is simple to use thanks to its markdown-based note-taking interface and it is lightweight],

  [File Synchronization], 
  [#link("https://owncloud.com/")[OwnCloud]], 
  [It supports a secured file synchronization across devices. We think that it is better than Nextcloud because it has a lighter setup and focuses mainly on file management and sync, which fits our primary needs. Additionally, it is self-hosted, so it ensures data privacy and security.],

  [Source Code Management], 
  [#link("https://about.gitea.com/")[Gitea]], 
  [Initially, we considered GitLab for its extensive features, but Gitea's is more lightweight. Furthermore, it is open-source, easy to set up and supports Git-based version control.],

  [Instant Messaging/Chat], 
  [#link("https://mattermost.com/")[Mattermost]], 
  [We chose it over Rocket.Chat due to compatibility issues on ARM-based devices. It is a scalable and secured chat solution that supports both direct and group messaging.],

  [Content Management], 
  [#link("https://gohugo.io/")[Hugo]], 
  [It is exceptionally fast (quick deployment) and supports markdown. It permits to easily create a blog or static website without the overhead of a dynamic CMS.],

  [Photo Management], 
  [#link("https://owncloud.com/")[OwnCloud]], 
  [It has tools for organizing and sharing photo libraries, so it prevents us from adding another service as we already would like deploy it for file synchronization.],

  [(Shared) Password Manager], 
  [#link("https://www.vaultwarden.net/")[Vaultwarden]], 
  [It is a lightweight Bitwarden fork for password management. It is efficient and self-hosted. It means that it requires fewer resources. It also allows secure storage and sharing of credentials among team members.],
)

#pagebreak()
= Deployment

== Install Docker

Firstly, we made a script, named `docker_install.bash`. It contains the commands provided by Docker to install the CLI. Thanks to it, we did not need to search for these commands every time.

== VMs creation

Thanks to the ISTIC platform for creating virtual machines, we will use these to run the services we have chosen and distribute them to multiple different machines to perform load balancing or failover later.

So, we started by logging on to the VM administration platform. Then, we created three virtual machines for our project. Here are the details about our VMs:

#table(
  columns: (auto, auto, auto),
  align: horizon,
  table.header(
    [*VM Name*], [*Password*], [*IP address*],
  ),
  [al-josso-chauvel-1], [password-vm-1], [148.60.11.59],
  [al-josso-chauvel-2], [password-vm-2], [148.60.11.37],
  [al-josso-chauvel-3], [password-vm-3], [148.60.11.76],
)

== Setting up Docker Swarm

To manage the services across multiple VMs, we initialized Docker Swarm. The swarm is managed by VM1 and we added VM2 and VM3 as worker nodes.

One of its pros is that Docker Swarm also provides load balancing. This ensures that incoming requests are distributed efficiently across the available nodes in the swarm.

To do that, we first initialized Swarm on VM1.

``` docker swarm init```

Then, we added VM2 and VM3 to the swarm using the command provided during initialization:

```
sudo docker swarm join --token 
SWMTKN-1-66r6d1lzzn8x1qfw1cvvzmt8se422zkij0pqkmjyuh35fscznk-6d2keacfuxbhcknf55sbd2dkb 148.60.11.59:2377
```

== VM Setup for Service and Database segmentation

Finally, we set up the VMs as detailed below to segment the services:

#table(
  columns: (auto, auto),
  align: horizon,
  table.header(
    [*VM Name*], [*Services*],
  ),
  [al-josso-chauvel-1], [
    - Runs Nginx as a reverse proxy
      - Manages external traffic
      - Manages SSL
      - Directs requests to internal services
      - Direct traffic based on subdomain
      - Provides basic HTTP authentication for added security.

    - Hugo
    - Keycloak
  ],
  [All the VMs], [
    All services and their databases are distributed across the VMs.
  ],
)

== SSL Certificate Setup with acme.sh

To secure the services with SSL, we used `acmesh.sh` to generate certificates. The configuration is managed in a Docker container. It makes updating certificates easy. The domain name must be entered 3 times in nginx.

== Service Configuration

=== Setting Up Domain Names

Using an existing domain from Tom (`aquabx.ovh`), we created subdomains for each service. Subdomains such as `owncloud.esir.aquabx.ovh` and `gitea.esir.aquabx.ovh` allow us to access each service independently while keeping traffic encrypted through SSL.

To deploy the services for this project, we used Docker Compose for service orchestration. This allowed us to define and manage multi-container applications across the swarm and to simplify scaling of services.

=== Advanced Service: Security with SSO (Keycloak Integration for Authentication)

To enhance authentication on Gitea and Memos, we added a Keycloak support. This addition allows centralizing identity and access management across the services. Therefore, it simplifies user login and authorization and ensures that the users' environment is secured and easier to use.

We could not implement it on the other services because, in some of them, it was not possible (Vaultwarden) and on the others, it was not free (for example on Mattermost).

Here is the Keycloak configuration for Gitea: 
#figure(image("img1.png"))

Here is the Keycloak configuration for Memos: 
#figure(image("img2.png", height: 10cm))

You can find in this same folder a video that explains how to configure keycloak. It is named `demo_config_keycloak.mp4`.

=== Base services

#table(
  columns: (auto, auto),
  inset: 5pt,

  [*Service (URL)*], [*Configuration*],

  [#link("https://esir.aquabx.ovh")[Hugo]], 
  [Served by the Hugo container on port `1313`
  
  We customized the hugo.toml file to update the site title and add navigation links to the services to ensure an easy access to the tools. Then, we integrated the Hugo theme lynx as a submodule to improve theme management and make the project repository lighter and more maintainable.
  ],

  [#link("https://keycloak.esir.aquabx.ovh")[Keycloak]], 
  [Authentication management with admin credentials stored in environment variables: `KC_BOOTSTRAP_ADMIN_USERNAME`, `KC_BOOTSTRAP_ADMIN_PASSWORD`],
)

=== Services

#table(
  columns: (auto, auto, auto),
  inset: 5pt,

  [*Service (URL)*], [*Database Configuration*], [*Persistent Storage*],

  [#link("https://vaultwarden.esir.aquabx.ovh")[Vaultwarden]], 
  [PostgreSQL: `db-vaultwarden`],
  
  [Database data: `db-vaultwarden-volume`],

  [#link("https://owncloud.esir.aquabx.ovh")[OwnCloud]], 
  [PostgreSQL: `db-owncloud`],
  [OwnCloud data: `owncloud-volume`],

  [#link("https://memos.esir.aquabx.ovh")[Memos]], 
  [PostgreSQL: `db-memos`],
  [Memos data: `memos-volume`],

  [#link("https://mattermost.esir.aquabx.ovh")[Mattermost]], 
  [PostgreSQL: `db-mattermost`],
  [Mattermost data: `mattermost-volume`],

  [#link("https://gitea.esir.aquabx.ovh")[Gitea]], 
  [PostgreSQL: `db-gitea`],
  [Gitea repository data: `gitea1-volume`
  
  Gitea configuration data: `gitea2-volume`],
)

=== Services status

Here is a table showing the status of all our services:

#table(
  columns: (auto, auto, auto, auto, auto, auto),
  inset: 5pt,

  [*Service*], [*Deployed*], [*Configured*], [*Password changed*],[*Functional*],  [*Extra: SSO*],

  [#link("https://www.usememos.com/")[Memos]], 
  [Yes],
  [Yes],
  [Yes],
  [Yes],
  [Yes],

  [#link("https://owncloud.com/")[OwnCloud]], 
  [Yes],
  [Yes],
  [Yes],
  [Yes],
  [No],

  [#link("https://about.gitea.com/")[Gitea]], 
  [Yes],
  [Yes],
  [Yes],
  [Yes],
  [Yes],

  [#link("https://mattermost.com/")[Mattermost]], 
  [Yes],
  [Yes],
  [Yes],
  [Yes],
  [No],

  [#link("https://gohugo.io/")[Hugo]], 
  [Yes],
  [Yes],
  [Yes],
  [Yes],
  [No],

  [#link("https://www.vaultwarden.net/")[Vaultwarden]], 
  [Yes],
  [Yes],
  [Yes],
  [Yes],
  [No],
)

=== Security and maintainability improvements with .env setup

All credentials were stored in environment variables to prevent exposure in the source code. 

To do that, we made a .env setup to improve the security by externalizing credentials from the code.

Therefore, we can use environment variables in the Docker Compose files like `${GITEA_POSTGRES_USER}` `${GITEA_POSTGRES_PASSWORD}` to improve security and maintainability.

This new feature allows us to update the deployment process by typing the following command: 
```
source .env && docker stack deploy -c <(docker compose config | (sed "/published:/s/\"//g") | (sed "/^name:/d")) stackdemo
```

_Remark: You can choose the stack name as you prefer (here it is set to stackdemo)_ 

This command loads the `.env` file before deploying. Furthermore, it converts the docker compose file format into a readable one for the Stack. This allows us to optimize compatibility for stack deployment and to simplify deploying with environment variables.

Here is an example of a .env file:

```
export DOMAIN=esir.aquabx.ovh

export GITEA_POSTGRES_USER=gitea-user
export GITEA_POSTGRES_PASSWORD=gitea-password

export MATTERMOST_POSTGRES_USER=mmuser
export MATTERMOST_POSTGRES_PASSWORD=mmuser_password

export MEMOS_POSTGRES_USER=memos-user
export MEMOS_POSTGRES_PASSWORD=memos-password

export OWNCLOUD_POSTGRES_USER=owncloud-user
export OWNCLOUD_POSTGRES_PASSWORD=owncloud-password

export VAULTWARDEN_POSTGRES_USER=vaultwarden-user
export VAULTWARDEN_POSTGRES_PASSWORD=vaultwarden-password

export KC_BOOTSTRAP_ADMIN_USERNAME=admin-keycloak
export KC_BOOTSTRAP_ADMIN_PASSWORD=admin-keycloak
```

A template file is provided at the root of the repository.

=== Redirect HTTP traffic to HTTPS

We configured Nginx to redirect HTTP traffic to HTTPS, ensuring secure communication.

=== Protected administrative endpoints

We made a `.htpasswd` a file to protected administrative endpoints with basic authentication.

=== Multi-Service Orchestration

We made a `compose.yml` file to allow independent configuration of each service while enabling centralized orchestration.
#pagebreak()
== Security Layers and Architecture

=== Security Layers

Concerning security layers, we have:

#table(
  columns: (auto, auto),
  align: horizon,
  table.header(
    [*Security layer*], [*Functionality*],
  ),
  [SSH Access], [
    - Managed via SSH keys for each VM
    - To control remote access.
  ],
  [SSL with Nginx], [Initially to restrict the connection among all services. Then, we removed it when they were set up.],
)

=== Architecture

Here is an example of a schema of our microservices architecture that shows all services and their connections. This is example because, as a reminder, all services are distributed across the VMs. We do not know in advance which service is in which VM, except for Nginx, Hugo and Keycloak on the VM1.

```
                     External Client
                           |
                        SSL/TLS
                           |
                          SSH
 __________________________|___________________________
|                     VPN Network                      |       
|______________________________________________________| 
|             _____________|______________             |     
|            |            VM1             |            |     
|            |____________________________|            |       
|            | Nginx (reverse proxy)      |            |            
|            | Hugo                       |            |         
|            | Keycloak                   |            | 
|            | Memos DB                   |            | 
|            | Mattermost service         |            | 
|            |____________________________|            |            
|              /                        \              |              
|             / SSH                      \ SSH         |
|  _________ /__________        _________ \__________  |                 
| |         VM2         |      |         VM3         | |
| |_____________________|      |_____________________| |              
| | Vaultwarden Service |      | Owncloud Service    | |          
| | Gitea service       |      | Owncloud DB         | |
| | Gitea DB            |      | Vaultwarden DB      | |
| | Mattermost DB       |      |                     | |
| | Memos Service       |      |                     | |
| |_____________________|      |_____________________| |     
|______________________________________________________|       
```
#pagebreak()
== Testing Deployed Services

Once all services were deployed, we conducted a series of tests to ensure that each service was properly accessible and usable through its designated subdomain.

=== Using a Web Browser
- We manually navigated to each subdomain (e.g., `https://memos.esir.aquabx.ovh`) using different web browsers to verify accessibility.  
- We observed whether the browser successfully loaded the intended service or displayed any errors such as, among others, `Page Not Found (404)` or `Service Unavailable” (503)`.  
- We also checked for `HTTPS redirection`, to ensure that entering, for example, `http://gitea.esir.aquabx.ovh` automatically redirected to the secure `https://gitea.esir.aquabx.ovh`.  
- We confirmed that a valid SSL certificate was applied to each subdomain by checking the padlock symbol in the browser and viewing certificate details to verify proper domain coverage and expiration date.

=== Using Curl

To validate at a deeper level, we executed the following `curl` commands for each subdomain:

==== Basic connectivity test: ``` curl -I https://<service-name>.esir.aquabx.ovh```

This returned an HTTP response headers, which we reviewed for a `200 OK` status, indicating successful connection.

- DNS Resolution Test: ```curl -v https://<service-name>.esir.aquabx.ovh```

The `-v` (for "verbose") option provided detailed information about the DNS resolution process and the TLS handshake. It allows us to confirm that the subdomain correctly resolved to the expected IP address.  

==== Hostname Testing:
```
curl --resolve <service-name>.esir.aquabx.ovh:443:<IP-address https://<service-name>.aquabx.ovh
```

This allowed us to explicitly specify the expected IP address for the subdomain. This test confirmed that the subdomain routed to the correct backend server. This was important to avoid potential DNS misconfiguration.  

==== Direct IP testing:  ```curl -I https://192.168.1.10```

We also tested direct IP address access to verify that the underlying server was reachable. While the service itself resolved successfully, accessing it via its IP address allowed us to ensure the server's network configuration was correct, regardless of DNS.  

==== Verifying No Redirection Errors 

We ensured there were no unexpected redirection loops (e.g., HTTP to HTTP instead of HTTP to HTTPS) or misrouted traffic due to improper Nginx or DNS configuration.

=== Service Functionality Testing

After confirming accessibility, we tested each service's basic functionality to ensure they performed as expected:

==== Core Operations Validation

We logged into each service and verified that key operations were functional (ensuring database connections were active and validating user creation, data retrieval and form submission processes). To enhance security, we changed the default credentials for each service.

=== Firewall and Network Response Check (to ensure proper connectivity and security)

==== Firewall rules review

We verified that the required ports (80 for HTTP and 443 for HTTPS) were open and that access was restricted to specific IP ranges where necessary.

==== Connectivity Testing:

We used ping to confirmed that traffic reached the server thanks to the command: ```ping <service-name>.esir.aquabx.ovh```  

==== Log Analysis:

We inspected firewall logs for any blocked requests to ensure traffic was not denied.

#pagebreak()
= Process to use the services

== Prerequisites

To access the services through the web browser, you will need to ensure the following.

=== SSL Certificates

Ensure SSL certificates are correctly set up, you have to:
- launch the project as a super administrator (sudo su)
- remove the HTTPS part of nginx
- launch the docker stack
- launch acmesh.sh
- put back the https part in the nginx config
- restart nginx

=== Docker Containers Running

Ensure all the Docker containers for services like Vaultwarden, Mattermost, OwnCloud, Gitea, etc., are up and running.

== Commands Reminder

=== Starting All Services 

```
source .env && docker stack deploy -c <(docker compose config | (sed "/published:/s/\"//g") | (sed "/^name:/d")) stackdemo
```

Details: 
- Uses the `compose.yml` file (which includes other files like `compose.gitea.yml`, etc...).
- Starts all services in detached mode (`-d`), so they will run in the background.

=== Stopping Services

```
docker stack rm stackdemo
```

Details: 
- Stops and removes all the containers and networks defined in the `compose.yml` and the included files.

=== Viewing Logs

```
docker service logs <service-container-name>
```

In order to see the logs of a specific container.

The <service-container-name> can be retrieved with `docker service ls`

=== Checking the Status of Services

```
docker service ps <service-container-name>
```

Details:
- Show the status the provided container.

The <service-container-name> can be retrieved with `docker service ls`

=== Building Services

Same as the Starting All Services part.

=== Accessing Containers

```
docker container exec <service-container-fullname> <command>
```

Details:
- Gives you a shell (`sh`) inside the service container

The <service-container-fullname> can be retrieved with `docker service ps` (in the NAMES column).
#pagebreak()
= Demonstration

You can find in this same folder brief video or live demo showing the services running. It is named `demo_generale.mp4`.

#pagebreak()
= Conclusion

In conclusion, our "ESIR-as-a-Service" project successfully provides a  platform designed to streamline academic and administrative processes at ESIR. Through careful selection of services and deployment strategies, we to managed to ensure a scalable, secure and user-friendly environment. We used Docker Swarm and SSL encryption to manage and secure services efficiently and we integrated Keycloak to improve authentication across platforms. We segmented the services across virtual machines to ensure effective resource distribution and load balancing. Overall, our project adhered to the instructions.

In the future, we could improve the platform by making it more scalable and efficient. For example, we could add more microservices for specific features or use tools like Kubernetes to manage services better. We could also set up continuous integration and continuous deployment (CI/CD) pipelines to automate testing, building and deploying, which would make the platform more reliable and efficient.

Concerning the module, the "Architecture Logicielle" course and the project were very interesting and practical, especially as we approach the end of our studies. It's a great evaluation because it focuses on skills that are directly relevant to our future careers. This is exactly the kind of module we need as we prepare to enter the professional world. However, we believe having more practical sessions would be beneficial, as it would allow us to better understand and absorb the concepts. Although there were already many practical sessions in the module, it would be helpful to have them spread out over a longer period, particularly between the start of the project and the submission deadline. This would help avoid the gap of time without practical sessions before the final submission.