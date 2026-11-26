#!/bin/bash
set -eu
umask 077
# Identidades descartáveis, sem senhas, apenas para o laboratório.
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
roles=(a b c)
for r in "${roles[@]}"; do
  mkdir -m 700 "$work/$r"
  uid="Admin ${r^^} <$r@hcd.invalid>"
  gpg --homedir "$work/$r" --batch --passphrase '' --quick-generate-key "$uid" rsa3072 cert,sign 30d
  fp=$(gpg --homedir "$work/$r" --with-colons --fingerprint "$uid" | awk -F: '$1=="fpr" {print $10;exit}')
  printf '%s\n' "$fp" > "$work/$r.fp"
  gpg --homedir "$work/$r" --batch --passphrase '' --quick-add-key "$fp" rsa3072 encr 30d
  gpg --homedir "$work/$r" --armor --export "$fp" > "$work/$r.asc"
done
# Cada administrador importa e certifica as chaves dos outros dois.
for r in "${roles[@]}"; do
  for peer in "${roles[@]}"; do
    [ "$r" != "$peer" ] || continue
    gpg --homedir "$work/$r" --import "$work/$peer.asc"
    gpg --homedir "$work/$r" --batch --yes --passphrase '' --quick-sign-key "$(cat "$work/$peer.fp")"
  done
done
printf 'API_TOKEN=FICTICIO_HCD\n' > "$work/config.txt"
gpg --homedir "$work/a" --batch --yes --passphrase '' --local-user "$(cat "$work/a.fp")" --recipient "$(cat "$work/b.fp")" --recipient "$(cat "$work/c.fp")" --output /evidencias/config.gpg --sign --encrypt "$work/config.txt"
for r in b c; do
  gpg --homedir "$work/$r" --batch --output "$work/$r.txt" --decrypt /evidencias/config.gpg
  cmp "$work/config.txt" "$work/$r.txt"
  echo "Administrador $r: decifragem confirmada"
  cat "$work/$r.txt"
done
# Exporta somente material público, incluindo certificações feitas por A.
for r in "${roles[@]}"; do
  gpg --homedir "$work/a" --armor --export "$(cat "$work/$r.fp")" > "/gpg/admin-${r}.asc"
done
gpg --homedir "$work/a" --armor --export > /evidencias/chaves-publicas.asc
