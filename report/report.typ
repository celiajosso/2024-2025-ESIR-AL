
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
Mission statement + objective + rules

#pagebreak()
= Part 1 : Selecting services

Here are solutions we selected for the features based on our startup’s requirements.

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
  [#link("https://immich.app/")[Immich]], 
  [It has a good photo management capabilities and allows smartphone syncing, easy access and secure storage.],

  [(Shared) Password Manager], 
  [#link("https://www.vaultwarden.net/")[Vaultwarden]], 
  [It is a lightweight Bitwarden fork for password management. It is efficient and self-hosted. It means that it requires fewer resources. It also allows secure storage and sharing of credentials among team members.],

  [Secure Connections (VPN)], 
  [#link("https://www.wireguard.com/")[WireGuard]], 
  [It is lightweight and is able to offer high-speed connections with simple configuration. It provides encrypted remote access, so it ensures secure connections to internal services and protects data traffic.],
)

#pagebreak()
= Part 2 : Deploying to Virtual Machines

Securing with a reverse proxy
microservice gateway ⇒ nginx
Basic auth with nginx
	Move to better authentication !

Deploying to Virtual Machines

attendu à la fin 
vm1 -> vm2 
    -> vm3

dans la vm1 on aurait nginx + quelques services et dans les autres vm, on a d’autres services

Pour les VM du TP de AL :
- VM1 :
nom : al-josso-chauvel-1
mdp : password-vm-1

- VM2 :
nom : al-josso-chauvel-2
mdp : password-vm-2

- VM3 :
nom : al-josso-chauvel-3
mdp : password-vm-3
Commande pour se connecter :
ssh zprojet@<nom-vm>.istic.univ-rennes1.fr

on a fait docker swarm

init (pour vm1)

+

sudo docker swarm join --token SWMTKN-1-66r6d1lzzn8x1qfw1cvvzmt8se422zkij0pqkmjyuh35fscznk-6d2keacfuxbhcknf55sbd2dkb 148.60.11.59:2377
This node joined a swarm as a worker.

(pour les autres)


CHAUVEL Tom
JOSSO Célia
https://gitlab.istic.univ-rennes1.fr/cejosso/esir-as-a-service-2024
al-josso-chauvel-1.istic.univ-rennes1.fr
al-josso-chauvel-2.istic.univ-rennes1.fr
al-josso-chauvel-3.istic.univ-rennes1.fr
148.60.11.59
148.60.11.37
148.60.11.76
??.esir.aquabx.ovh


vm1 : nginx + hugo
vm2 : vaultwarden + gitea
vm3 : tout le reste 

on a mis une contrainte sur le placement avec docker swarm pour que nous avions que hugo et nginx sur la vm1 et nulle part d’autre

on a fait les compose séparement pour que ce soit séparé et qu’on ait 1 db dédiée pour certains services

certbot

Setting up domain names
on a pris le domaine de tom déjà existant et on a fait un sous domaine pour notre appli


#pagebreak()
= Part 3 : Advanced services

#pagebreak()
= Conclusion

#pagebreak()
= Additionnal notes

repository : https://gitlab.istic.univ-rennes1.fr/cejosso/esir-as-a-service-2024

to think about : 
readme
deliverables
