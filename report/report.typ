
#let title = "Project\nThe ESIR-as-a-Service Startup"
#let course_id = "AL-S7"
#let instructor = "Walter RUDAMETKIN, Paul TEMPLE"
#let due_time = "Due on : 17 November 2024 at 11.59pm"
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
  align(center, text(15pt)[_Responsables: #professor_name _])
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

#highlight("
Mission statement + objective + rules
repository : https://gitlab.istic.univ-rennes1.fr/cejosso/esir-as-a-service-2024
")

= Additional notes

#highlight("
readme

- Any additional functionalities or configurations that you have provided.

si on a le temps : 
Bonuses for using additional features such as monitoring, scaling, automated SSL setup, homepage, isolation protection, or advanced configurations.

- Security and optimization enhancements: container resource limitations or basic container hardening, reverse proxy configuration, single-sign-on.

pour la doc : 
- dire comment on a déployé les services
- étapes pour reproduire le setup
")

#pagebreak()
= Part 1 : Selecting services

Here are the services we selected for the features based on our startup’s requirements.

#table(
  columns: (auto, auto, auto),
  inset: 3pt,

  [*Feature*], [*Chosen Service*], [*Why This Choice?*],

  [Note-Taking], 
  [#link("https://www.usememos.com/")[Memos]], 
  [It is simple to use thanks to its markdown-based note-taking interface, and it is lightweight],

  [File Synchronization], 
  [#link("https://owncloud.com/")[OwnCloud]], 
  [It supports a secured file synchronization across devices. We think that it is better than Nextcloud because it has a lighter setup and focuses mainly on file management and sync, which fits our primary needs.],

  [Source Code Management], 
  [#link("https://about.gitea.com/")[Gitea]], 
  [Initially, we considered GitLab for its extensive features, but Gitea's is more lightweight. Furthermore, it is open-source, easy to set up, and supports Git-based version control.],

  [Instant Messaging/Chat], 
  [#link("https://mattermost.com/")[Mattermost]], 
  [We chose it over Rocket.Chat due to compatibility issues on ARM-based devices. It is a scalable and secured chat solution that supports both direct and group messaging.],

  [Content Management], 
  [#link("https://gohugo.io/")[Hugo]], 
  [It is exceptionally fast (quick deployment), it allows version control, and supports markdown. It permits to easily create a blog or static website without the overhead of a dynamic CMS.],

  [Photo Management], 
  [#link("https://owncloud.com/")[OwnCloud]], 
  [...],

  [(Shared) Password Manager], 
  [#link("https://www.vaultwarden.net/")[Vaultwarden]], 
  [It is a lightweight Bitwarden fork for password management. It is efficient and self-hosted. It means that it requires fewer resources. It also allows secure storage and sharing of credentials among team members.],

  [Secure Connections (VPN)], 
  [#link("https://www.wireguard.com/")[WireGuard]], 
  [It is lightweight and is able to offer high-speed connections with simple configuration. It provides encrypted remote access, so it ensures secure connections to internal services and protects data traffic.],
)

#pagebreak()
= Part 2 : Deploying to Virtual Machines

Thanks to the ISTIC platform to create virtual machines, we will be using these to run the services we have chosen and distribute them to multiple different machines to perform load balancing or failover later.

So we began this part by connecting us to the VM administration page here and create three initial virtual machines for our project. Here are the details about our VMs.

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

Firstly, we made a script, named `docker_install.bash` that installs Docker and its components on each VM by adding Docker’s GPG key, setting up Docker’s repository, and installing necessary tools. It permits us to save time on Docker setup.

To manage the services across multiple VMs, we initialized Docker Swarm. The swarm was initiated on VM1 and joined by VM2 and VM3 as worker nodes.

To do that, we initialized Swarm on VM1.

``` docker swarm init```

Then, we joined VM2 and VM3 to Swarm :

```
sudo docker swarm join --token 
SWMTKN-1-66r6d1lzzn8x1qfw1cvvzmt8se422zkij0pqkmjyuh35fscznk-6d2keacfuxbhcknf55sbd2dkb 148.60.11.59:2377
```

Finally, we made a VM Setup as detailed below to segment the services :

#table(
  columns: (auto, auto),
  align: horizon,
  table.header(
    [*VM Name*], [*Services*],
  ),
  [al-josso-chauvel-1], [
    - Runs Nginx as a reverse proxy
      - Manages external traffic
      - Directs requests to internal services
    - Hugo
  ],
  [al-josso-chauvel-2], [
    - Vaultwarden
    - Gitea 
  ],
  [al-josso-chauvel-3], [All remaining services],
)

Concerning security layers, we have :

#table(
  columns: (auto, auto),
  align: horizon,
  table.header(
    [*Security layer*], [*Functionality*],
  ),
  [VPN Access], [To secure inter-VM communication],
  [SSH Access], [
    - Managed via SSH keys for each VM
    - To control remote access.
  ],
  [SSL with Nginx], [To ensure encrypted connections to all exposed services through subdomains.],
)

== Service Placement and Deployment

By using Docker Swarm (service placement constraints), we ensured that each service runs only on the designated VM. Furthermore, we isolated some of the services with dedicated Docker Compose files to separate databases where necessary. It ensures data integrity and better resource allocation.

== Nginx Configuration for Reverse Proxy and SSL

We used Nginx as a reverse proxy on VM1 to manage SSL and direct traffic based on subdomain. Nginx also provides basic HTTP authentication for added security.

== SSL Certificate Setup with Certbot

To secure the services with SSL, we used Certbot to generate certificates. The configuration is managed by `acmesh.sh` in a Docker container. It makes it easy to update certificates.

== Setting Up Domain Names

Using an existing domain from Tom (`aquabx.ovh`), we created subdomains for each service. Subdomains such as `owncloud.esir.aquabx.ovh` and `gitea.esir.aquabx.ovh` allow us to access each service independently while keeping traffic encrypted through SSL.

== Testing Deployed Services

Once all services were deployed, we conducted a series of tests:
- We ensured each service was accessible through its designated subdomain.
- We confirmed that SSL certificates were correctly applied to each subdomain.
- We verified that Nginx correctly routed traffic based on the subdomains
- We verified that HTTP authentication is operational.
- For each service, we verified that basic functionality were performed to confirm database connections and core operations.

== Architecture

Here is a schema of your microservices architecture that shows all services and their connections.

#pagebreak()
#highlight("
Je suis pas sûre du schéma du coup je l'ai pas fait tout beau au propre
")

```
           External Client
                 |
              SSL/TLS
                 |
                SSH
_________________|______________________
|          VPN Network                 |        
|______________________________________| 
|        ________|______________       |     
|       |     VM1               |      |     
|        _______________________       |       
|       | Nginx (reverse proxy) |      |            
|       | Hugo                  |      |            
|        _______________________       |            
|          /                \          |                         
|         / SSH              \ SSH     |                  
|  _____ /_______        _____\_______ |                    
| |     VM2     |      |     VM3     | |            
|  _____________        _____________  |          
| | Vaultwarden |      | Owncloud    | |           
| | Gitea       |      | Mattermost  | |                
|  _____________       | Memos       | |            
|                      | Wireguard   | |           
|                       _____________  |      
_______________________________________|      
```

== Hugo Configuration Customization

We customized the hugo.toml file to update the site title and add navigation links to the services to ensures an easy access to the tools. By doing it, we removed the unnecessary default archetypes and public-facing HTML/XML files to have a cleaner project structure.

Then, we integrated the Hugo theme lynx as a submodule to improve theme management and make the project repository lighter and more maintainable. Furthermore, to enable an easy access to the theme repository, and consequently to allow us to pull updates directly from the theme's source at any time, we added it the .gitmodules configuration.

#pagebreak()
= Part 3 : Advanced services

== Security and maintainability improvements with .env setup

We made a .env setup to improve the security by externalizing credentials from the code.

Therefore, we can use environment variables in the Docker Compose files like `${GITEA_POSTGRES_USER}` `${GITEA_POSTGRES_PASSWORD}` to improve security and maintainability.

This new feature permits us to update the deployment process by typing the following command : 
```
source .env && docker stack deploy -c <(docker compose config | (sed "/published:/s/\"//g") | (sed "/^name:/d")) stackdemo
```

This command loads the `.env` file before deploying. It does it by passing the Docker Compose configuration through docker stack deploy. The `sed` permits to remove extra quotes around `published:` values and omit the `name:` field. This allows us to optimize compatibility for stack deployment and to simplify deploying with environment variables.

== Keycloak Integration for Authentication

To enhance authentication on Gitea and Memos, we added a Keycloak support. This addition permits to centralize identity and access management across the services. Therefore, it simplifies user login and authorization and ensures that the users' environment is secured and easier to use.

We couldn't make it on the other services because, in some of them, it was impossible, and on the others, it was not free (for example in Mattermost).

= Services status

Here is a table providing the status of all our services :

#table(
  columns: (auto, auto, auto, auto, auto, auto),
  inset: 5pt,

  [*Service*], [*Deployed*], [*Configured*], [*Functional*], [*Extra : Secured*], [*Extra : Load-tested*],

  [#link("https://www.usememos.com/")[Memos]], 
  [Yes],
  [Yes],
  [Yes],
  [Yes],
  [No],

  [#link("https://owncloud.com/")[OwnCloud]], 
  [Yes],
  [Yes],
  [Yes],
  [No],
  [No],

  [#link("https://about.gitea.com/")[Gitea]], 
  [Yes],
  [Yes],
  [Yes],
  [Yes],
  [No],

  [#link("https://mattermost.com/")[Mattermost]], 
  [Yes],
  [Yes],
  [Yes],
  [No],
  [No],

  [#link("https://gohugo.io/")[Hugo]], 
  [Yes],
  [Yes],
  [Yes],
  [No],
  [No],

  [#link("https://www.vaultwarden.net/")[Vaultwarden]], 
  [Yes],
  [Yes],
  [Yes],
  [No],
  [No],

  [#link("https://www.wireguard.com/")[WireGuard]], 
  [Yes],
  [Yes],
  [Yes],
  [No],
  [No],
)


#pagebreak()
= Demonstration

#highlight("
A brief video or live demo showing the services running and how they interact (if applicable).
")

#pagebreak()
= Conclusion

#highlight("
- Any feedback or improvements you’d like to propose to the Architecture Logiciel course and the project.
")
