FROM ghcr.io/linuxserver/baseimage-alpine:3.22

ENV \
	TZ=America/New_York

COPY requirements /

RUN \
	echo "*** Upgrade base image packages ***" && \
	apk upgrade --no-cache && \
	echo "*** Install build dependencies ***" && \
	apk add --no-cache --virtual .build-deps py3-pip && \
	echo "*** Install required packages ***" && \
	apk add --no-cache $(cat alpine-requirements.txt) && \
        echo "*** Add Python requirements ***" && \
        python -m venv /app && \
        cd /app && \
        . ./bin/activate && \
        pip install --upgrade -r /python-requirements.txt && \
        echo "*** Remove pip, which is only needed to build ***" && \
        pip uninstall -y pip && \
	echo "*** Clean up build dependencies ***" && \
	apk del --purge .build-deps && \
	rm -rf *requirements.txt

COPY root /

COPY app /app

WORKDIR /config

VOLUME "/config"

