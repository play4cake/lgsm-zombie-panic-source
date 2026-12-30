#!/usr/bin/env bash
# EN: Adds the 32-bit libraries that ZPS needs but the LinuxGSM image doesn't have.
#   The game ships zps/bin/libcurl.so built for Ubuntu 18.04. Without its old libldap and libssl the
#   server dies with "Segmentation fault" right after loading the VPK files.
#   Libraries go to zps/bin inside the data folder, so they survive a new container. Nothing is
#   installed into the system.
#
#   Runs INSIDE the container as root. setup.sh --finish does it for you:
#     docker exec -i -u root lgsm-zps bash -s < tools/fix-libs.sh
# RU: Добавляет 32-битные библиотеки, которые нужны ZPS, но которых нет в образе LinuxGSM.
#   С игрой идёт zps/bin/libcurl.so, собранная для Ubuntu 18.04. Без нужных ей старых libldap и libssl
#   сервер падает с "Segmentation fault" сразу после загрузки файлов VPK.
#   Библиотеки кладутся в zps/bin в папке данных, поэтому переживают новый контейнер. В систему
#   ничего не ставится.
#
#   Работает ВНУТРИ контейнера от root. setup.sh --finish делает это за вас:
#     docker exec -i -u root lgsm-zps bash -s < tools/fix-libs.sh
set -euo pipefail
DST="${1:-/data/serverfiles/zps/bin}"
[[ -d "$DST" ]] || { echo "no folder $DST - is the game installed?" >&2; exit 1; }
W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT
chmod 755 "$W"; cd "$W"

# EN: Two packages from the Ubuntu 18.04 archive. It is plain http, so check the sums.
# RU: Два пакета из архива Ubuntu 18.04. Там обычный http, поэтому проверяем контрольные суммы.
B=http://archive.ubuntu.com/ubuntu/pool/main
curl -fsSL --retry 3 -o ldap.deb "$B/o/openldap/libldap-2.4-2_2.4.45+dfsg-1ubuntu1.11_i386.deb"
curl -fsSL --retry 3 -o ssl.deb  "$B/o/openssl1.0/libssl1.0.0_1.0.2n-1ubuntu5.13_i386.deb"
sha256sum -c --quiet <<'SUMS'
044bd4ff5177b2a215c0f71c53a9557403fa58137c3bc2793e244481967ef998  ldap.deb
2503142c566e262a35570e993df4209179589b285f4ff2902dcaa71ee259dea6  ssl.deb
SUMS

# EN: Their dependencies, always from Ubuntu 24.04. The image is based on a newer Ubuntu, and its
#   OpenSSL 3.5 is not the version this set was tested with (a mix of versions = crash loop).
#   A separate apt folder is used, so the container's own package lists do not change.
# RU: Их зависимости, всегда из Ubuntu 24.04. Образ основан на более новой Ubuntu, и её
#   OpenSSL 3.5 - не та версия, с которой проверен этот набор (смесь версий = падения по кругу).
#   Используется отдельная папка apt, поэтому списки пакетов самого контейнера не меняются.
KEY=/usr/share/keyrings/ubuntu-archive-keyring.gpg
[[ -f "$KEY" ]] || { echo "no $KEY in this image" >&2; exit 1; }
mkdir -p apt/lists/partial apt/cache/archives/partial
for suite in noble noble-updates noble-security; do
  echo "deb [arch=i386 signed-by=$KEY] http://archive.ubuntu.com/ubuntu $suite main universe"
done > apt/sources.list
: > apt/status
APT=(-qq -o APT::Architecture=i386 -o APT::Architectures::=i386 -o APT::Sandbox::User=root
     -o Dir::Etc::sourcelist="$W/apt/sources.list" -o Dir::Etc::sourceparts=/dev/null
     -o Dir::Etc::preferencesparts=/dev/null -o Dir::State::status="$W/apt/status"
     -o Dir::State::lists="$W/apt/lists" -o Dir::Cache="$W/apt/cache")
apt-get "${APT[@]}" update
apt-get "${APT[@]}" download \
  libgnutls30t64 libgssapi3t64-heimdal libsasl2-2 libasn1-8t64-heimdal libcom-err2 libssl3t64 \
  libgmp10 libhcrypto5t64-heimdal libheimntlm0t64-heimdal libhogweed6t64 libidn2-0 libnettle8t64 \
  libp11-kit0 libroken19t64-heimdal libtasn1-6 libcrypt1 libheimbase1t64-heimdal \
  libkrb5-26t64-heimdal libunistring5 libwind0t64-heimdal libhx509-5t64-heimdal libsqlite3-0
for d in *.deb; do dpkg-deb -x "$d" x; done

mkdir out
for so in liblber-2.4.so.2 libldap_r-2.4.so.2 libssl.so.1.0.0 libcrypto.so.1.0.0 \
          libgnutls.so.30 libgssapi.so.3 libsasl2.so.2 libasn1.so.8 libcom_err.so.2 \
          libcrypto.so.3 libgmp.so.10 libhcrypto.so.5 libheimntlm.so.0 libhogweed.so.6 \
          libidn2.so.0 libnettle.so.8 libp11-kit.so.0 libroken.so.19 libtasn1.so.6 \
          libcrypt.so.1 libheimbase.so.1 libkrb5.so.26 libunistring.so.5 libwind.so.0 \
          libhx509.so.5 libsqlite3.so.0; do
  cp -a x/usr/lib/i386-linux-gnu/$so* out/
done
chown -hR 1000:1000 out

# EN: Can the loader find everything now? Check before anything is copied to the game.
# RU: Находит ли загрузчик теперь всё? Проверяем до того, как что-то копировать в игру.
missing="$(cd "$DST/../.." && LD_LIBRARY_PATH=".:bin:zps/bin:$W/out" ldd zps/bin/libcurl.so zps/bin/server_srv.so 2>&1 | grep 'not found' | sort -u || true)"
[[ -z "$missing" ]] || { echo "still missing:" >&2; echo "$missing" >&2; exit 1; }

# EN: libsqlite3 goes last: setup.sh looks for it to see that this step is complete
# RU: libsqlite3 копируется последней: по ней setup.sh видит, что этот шаг завершён
find out -mindepth 1 ! -name 'libsqlite3*' -exec cp -a -t "$DST" {} +
cp -a out/libsqlite3* "$DST/"
echo "OK: libraries are in $DST"
