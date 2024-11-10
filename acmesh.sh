sudo docker run --rm  -it  \
  -v ./acme.sh:/acme.sh  \
  neilpang/acme.sh --issue --server letsencrypt  \
  -d esir.aquabx.ovh \
  -d owncloud.esir.aquabx.ovh \
  -d memos.esir.aquabx.ovh \
  -d gitea.esir.aquabx.ovh \
  -d vaultwarden.esir.aquabx.ovh \
  -d mattermost.esir.aquabx.ovh \
  -d keycloak.esir.aquabx.ovh \
  -w /acme.sh
