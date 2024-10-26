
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

= Introduction
Mission statement + objective + rules

= Part 1 : Selecting services

do not forget to include link and the write better (example: table)

Feature
Chosen service
Why this choice ?
Note taking
Memos


File synchronization
https://owncloud.com/


Source code management
https://about.gitea.com/
because gitlab is too heavy

Instant messaging/chat
Matermost
we wanted to use rocket.chat it does not work for arm…

Content management
Hugo

(Shared) Password manager
vaultwarden/server

Secure Connections (VPN)
Wireguard

= Part 2 : Deploying to Virtual Machines

Securing with a reverse proxy
microservice gateway ⇒ nginx
Basic auth with nginx
	Move to better authentication !

Deploying to Virtual Machines

attendu à la fin 
 _ vm3
/
-> vm1           
\_ vm2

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
*.esir.aquabx.ovh


vm1 : nginx + hugo
vm2 : vaultwarden + gitea
vm3 : tout le reste 

on a mis une contrainte sur le placement avec docker swarm pour que nous avions que hugo et nginx sur la vm1 et nulle part d’autre

on a fait les compose séparement pour que ce soit séparé et qu’on ait 1 db dédiée pour certains services

certbot

Setting up domain names
on a pris le domaine de tom déjà existant et on a fait un sous domaine pour notre appli



= Part 3 : Advanced services


= Conclusion

= Additionnal notes

repository : https://gitlab.istic.univ-rennes1.fr/cejosso/esir-as-a-service-2024

to think about : 
readme
deliverables
