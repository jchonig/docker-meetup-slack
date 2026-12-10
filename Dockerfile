FROM lsiobase/alpine:3.25@sha256:76d42714c745a8f4c6592ca6f714bb82978488f57801219d264ff060b2a137c7

ENV \
	TZ=America/New_York

COPY --chmod=u=rwX,go=rX requirements /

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

COPY --chmod=u=rwX,go=rX root /

COPY --chmod=u=rwX,go=rX app /app

WORKDIR /config

VOLUME "/config"

