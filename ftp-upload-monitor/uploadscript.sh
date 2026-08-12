#!/bin/sh

file="$1"

DIR='/usr/home/ftp/hidden/.exe'
DIR2='/usr/home/sysadm/hidden/.exe'

case "$file" in
*.exe)
	cp "$file" "$DIR"
	mv "$file" "$DIR2" 
	user="$UPLOAD_USER"
	if [ "$user" = 'ftpuser1' ]; then
		user='ftp-vip1'
	elif [ "$user" = 'ftpuser2' ]; then
		user='ftp-vip2'
	fi
	logger "$file violate file detected. Uploaded by $user."
	tail -1 /var/log/messages >> /home/ftp/public/pureftpd.viofile
	tail -1 /var/log/messages >> /home/sysadm/public/pureftpd.viofile
	;;
*)
	;;
esac
