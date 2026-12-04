# shevchenko.js military extension

An extension for [shevchenko.js](https://github.com/tooleks/shevchenko-js) that declines Ukrainian military ranks and appointments.

![NPM Version](https://img.shields.io/npm/v/shevchenko-ext-military)
![NPM Downloads](https://img.shields.io/npm/dm/shevchenko-ext-military?label=npm%20downloads)

## User Guide

### Installation

#### npm

Install the library and the extension with [npm](https://docs.npmjs.com):

```bash
npm install --save shevchenko@^4.0.0 shevchenko-ext-military
```

### Import

The package has a CommonJS module and an ECMAScript module.

#### CommonJS

```JavaScript
const { militaryExtension } = require('shevchenko-ext-military');
```

#### ECMAScript

```JavaScript
import { militaryExtension } from 'shevchenko-ext-military';
```

### Use Cases

#### Decline a military rank and appointment

Register the extension once. Then pass `militaryRank` and `militaryAppointment` together with the name. This example puts all fields in the genitive case.

```JavaScript
const shevchenko = require('shevchenko');
const { militaryExtension } = require('shevchenko-ext-military');

shevchenko.registerExtension(militaryExtension);

async function main() {
  const genitive = await shevchenko.inGenitive({
    gender: 'masculine',
    militaryAppointment: 'помічник гранатометника',
    militaryRank: 'солдат',
    familyName: 'Шевченко',
    givenName: 'Тарас',
    patronymicName: 'Григорович',
  });

  console.log(genitive); // { militaryAppointment: "помічника гранатометника", militaryRank: "солдата", familyName: "Шевченка", givenName: "Тараса", patronymicName: "Григоровича" }
}

main().catch((error) => console.error(error));
```

### Other languages

You can also use the extension outside JavaScript. It is published as a single file, `military-extension.mjs`, in the [extension format](https://github.com/tooleks/shevchenko-js/tree/main/wasm#extension-format). This file works with:

* the [WebAssembly module](https://github.com/tooleks/shevchenko-js/tree/main/wasm);
* the [HTTP API](https://hub.docker.com/r/tooleks/shevchenko).

#### Download

Download `military-extension.mjs` from the [latest release](https://github.com/tooleks/shevchenko-ext-military/releases/latest). Then check its checksum:

```bash
wget https://github.com/tooleks/shevchenko-ext-military/releases/latest/download/military-extension.mjs
wget https://github.com/tooleks/shevchenko-ext-military/releases/latest/download/military-extension.mjs.sha256
sha256sum -c military-extension.mjs.sha256
```

You can also check where and how the file was built (build provenance) with the [GitHub CLI](https://cli.github.com):

```bash
gh attestation verify military-extension.mjs --repo tooleks/shevchenko-ext-military
```

#### Python

First, set up the [Python example](https://github.com/tooleks/shevchenko-js/tree/main/wasm/examples/python) of the WebAssembly module.

Then load the extension and pass the military fields together with the name:

```python
from shevchenko_wasm import in_genitive, load_extension

load_extension("military-extension.mjs")  # ["military_rank", "military_appointment"]

output = in_genitive(
    gender="masculine",
    military_appointment="помічник гранатометника",
    military_rank="солдат",
    family_name="Шевченко",
    given_name="Тарас",
    patronymic_name="Григорович",
)

print(output.given_name, output.patronymic_name, output.family_name)  # Тараса Григоровича Шевченка
print(output.extra_fields)  # {'military_rank': 'солдата', 'military_appointment': 'помічника гранатометника'}
```

Notes:

* In Python, the field names use snake_case: `military_rank` and `military_appointment`.
* An extension applies only to the object that loaded it. The module-level `load_extension` function loads it for the module-level functions.

#### Docker (HTTP API)

Put `military-extension.mjs` in a directory. Mount this directory to `/app/extensions` in the container:

```bash
docker run --pull always --name shevchenko -p 3000:3000 -v "$PWD/extensions":/app/extensions:ro -d tooleks/shevchenko
```

Check that the server loaded the extension:

```bash
wget -qO- http://localhost:3000/
```

```json
{"name":"shevchenko","version":"X.X.X","extensions":[{"name":"military-extension.mjs","fieldNames":["militaryRank","militaryAppointment"]}]}
```

Send the military fields together with the name.

Request:

```http
POST /genitive HTTP/1.1
Host: localhost:3000
Content-Type: application/json

{
  "gender": "masculine",
  "militaryAppointment": "помічник гранатометника",
  "militaryRank": "солдат",
  "familyName": "Шевченко",
  "givenName": "Тарас",
  "patronymicName": "Григорович"
}
```

Response:

```http
HTTP/1.1 200 OK
Content-Type: application/json; charset=utf-8

{
  "givenName": "Тараса",
  "patronymicName": "Григоровича",
  "familyName": "Шевченка",
  "militaryRank": "солдата",
  "militaryAppointment": "помічника гранатометника"
}
```

The other endpoints of the [HTTP API](https://hub.docker.com/r/tooleks/shevchenko) accept the same fields.
