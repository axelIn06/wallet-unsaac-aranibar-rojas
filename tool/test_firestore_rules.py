"""Prueba las reglas del proyecto demo en los emuladores Auth y Firestore."""
import json
import secrets
from urllib.error import HTTPError
from urllib.request import Request, urlopen

PROJECT = "demo-wallet-unsaac"
AUTH = "http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/accounts:signUp?key=demo"
ROOT = f"projects/{PROJECT}/databases/(default)/documents"
API = "http://127.0.0.1:8080/v1/"


def call(url, data=None, token=None):
    headers = {"Content-Type": "application/json"}
    if token:
        headers["Authorization"] = "Bearer " + token
    body = None if data is None else json.dumps(data).encode()
    try:
        with urlopen(Request(url, data=body, headers=headers), timeout=20) as response:
            return response.status, json.load(response)
    except HTTPError as error:
        return error.code, json.load(error)


def account():
    code, result = call(AUTH, {"email": secrets.token_hex(8) + "@example.test",
                               "password": secrets.token_hex(16), "returnSecureToken": True})
    assert code == 200, code
    return result["localId"], result["idToken"]


def check(label, status, expected):
    assert status == expected, f"{label}: esperado {expected}, recibido {status}"
    print(f"{label}: HTTP {status}")


def run():
    a, token_a = account()
    b, token_b = account()
    date = {"timestampValue": "2026-11-23T12:00:00Z"}

    def path(uid, key="prueba"):
        return f"{ROOT}/users/{uid}/transactions/{key}"

    def commit(token, write):
        return call(API + ROOT + ":commit", {"writes": [write]}, token)[0]

    def write(uid, key, fields, create=False):
        transforms = ["createdAt", "updatedAt"] if create else ["updatedAt"]
        result = {"update": {"name": path(uid, key), "fields": fields},
                  "updateTransforms": [{"fieldPath": k, "setToServerValue": "REQUEST_TIME"} for k in transforms]}
        if not create:
            result["updateMask"] = {"fieldPaths": list(fields)}
        return result

    for uid, token, label in [(a, token_a, "A"), (b, token_b, "B")]:
        fields = {"title": {"stringValue": "Libro"}, "category": {"stringValue": "Estudios"},
                  "type": {"stringValue": "expense"}, "date": date, "amount": {"doubleValue": 12.34},
                  "createdBy": {"stringValue": uid}, "deletedAt": {"nullValue": None}}
        check(label + " crea documento propio", commit(token, write(uid, "prueba", fields, True)), 200)
        check(label + " lee documento propio", call(API + path(uid), token=token)[0], 200)
        check(label + " crea monto negativo", commit(token, write(uid, "invalido", dict(fields, amount={"integerValue": "-1"}), True)), 403)
        check(label + " crea tipo desconocido", commit(token, write(uid, "tipo-invalido", dict(fields, type={"stringValue": "otro"}), True)), 403)
    check("A lee datos de B", call(API + path(b), token=token_a)[0], 403)
    check("B lee datos de A", call(API + path(a), token=token_b)[0], 403)
    check("Acceso anónimo", call(API + path(a))[0], 403)
    check("B edita datos de A", commit(token_b, write(a, "prueba", {"title": {"stringValue": "Otro"}})), 403)
    check("A cambia autor", commit(token_a, write(a, "prueba", {"createdBy": {"stringValue": b}})), 403)
    check("A cambia fecha de creación", commit(token_a, write(a, "prueba", {"createdAt": date})), 403)
    check("A elimina de forma lógica", commit(token_a, write(a, "prueba", {"deletedAt": date})), 200)
    check("A restaura el mismo documento", commit(token_a, write(a, "prueba", {"deletedAt": {"nullValue": None}})), 200)
    check("B elimina documento de A", commit(token_b, {"delete": path(a)}), 403)
    check("A elimina su documento de prueba", commit(token_a, {"delete": path(a)}), 200)


if __name__ == "__main__":
    run()
