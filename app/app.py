import os
from flask import Flask

app = Flask(__name__)

@app.route("/")
def home():
    return "DevOps Project is Running!"

@app.route("/health")
def health():
    return {"status": "healthy"}

if __name__ == "__main__":
    host = os.getenv("APP_HOST", "127.0.0.1")
    port = int(os.getenv("APP_PORT", "5000"))
    app.run(host=host, port=port)
