source .env && sudo docker run --rm  -it  \
  -v ./acme.sh:/acme.sh  \
  neilpang/acme.sh --issue --server letsencrypt  \
  -d $DOMAIN \
  -d owncloud.$DOMAIN \
  -d memos.$DOMAIN \
  -d gitea.$DOMAIN \
  -d vaultwarden.$DOMAIN \
  -d mattermost.$DOMAIN \
  -d keycloak.$DOMAIN \
  -w /acme.sh