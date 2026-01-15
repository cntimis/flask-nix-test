from flask import Flask

app = Flask(__name__)

@app.route("/")
def hello():
    return {"status": "success", "message": "Nix + Attic testing server is online!"}

if __name__ == "__main__":
    # 0.0.0.0 allows access from outside the container/localhost
    app.run(host="0.0.0.0", port=5000)
