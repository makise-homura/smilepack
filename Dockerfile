FROM python:3.4
SHELL ["/bin/bash", "-c"]
EXPOSE 5000

ARG superuser=root
ARG supassword=root1234
ARG source=https://github.com/andreymal/smilepack.git

ADD $source /smilepack

ENV PATH="/root/.local/share/fnm:$PATH"
ENV PYTHONWARNINGS="ignore"
ENV npm_config_loglevel="error"

RUN curl -sSo- https://fnm.vercel.app/install | bash
RUN fnm install 12

RUN pip install --upgrade pip
RUN pip install virtualenv

WORKDIR /smilepack
RUN virtualenv env
RUN source env/bin/activate && pip install mysqlclient==1.4.6 markupsafe==1.1.1 flask-babel==1.0.0 werkzeug==0.16.1 flask-limiter==1.5 flask==1.0.4 flask-login==0.5.0 limits==1.6 jsonschema==1.3.0 pony==0.6.4 scrypt==0.7.1
RUN eval "$(fnm env --shell bash)" && source env/bin/activate && make develop
RUN source env/bin/activate && echo -e "$superuser\n$supassword\n$supassword" | smilepack createsuperuser

CMD ["/bin/bash", "-c", "source env/bin/activate && smilepack runserver -h 0.0.0.0"]
