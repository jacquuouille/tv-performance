FROM evidencedev/serve:latest

COPY --chown=evidence:evidence . /project

CMD ["evidence", "serve", "--host", "0.0.0.0"]
