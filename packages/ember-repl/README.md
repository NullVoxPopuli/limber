# ember-repl

[![npm version](https://badge.fury.io/js/ember-repl.svg)](https://badge.fury.io/js/ember-repl)
[![CI](https://github.com/NullVoxPopuli/ember-repl/actions/workflows/ci.yml/badge.svg?branch=main&event=push)](https://github.com/NullVoxPopuli/ember-repl/actions/workflows/ci.yml)

## Documentation

Docs are here: https://limber.glimdown.com/docs/ember-repl

## Compatibility

- Vite 6+
- ember-source 7.1+, or 6.8+ with [the `element` polyfill](#ember-older-than-71)

### Ember older than 7.1

`ember-repl` makes `ember-primitives` available to the code it compiles, and `ember-primitives` uses the `element` keyword, which is built in from ember-source 7.1. For older versions, install `ember-element-helper` 1.1 or newer, and add its template transform to `babel-plugin-ember-template-compilation`:

```js
// babel.config.mjs
export default {
  plugins: [
    [
      "babel-plugin-ember-template-compilation",
      { transforms: ["ember-element-helper/template-transform" /* ... */] },
    ],
    // ...
  ],
};
```

## Security

Many developers know that evaluating runnable user input is a huge security risk.
To mitigate risk, this library should not be used in an environment that has access to
sensitive data. Additionally, end-users of this library (users of the consuming app) should
be made aware of the risk so that they themselves do not paste foreign / unrecognized /
untrusted code into the REPL.

This library itself will stay as up to date as possible, and if there are any security concerns,
please email security [at] nullvoxpopuli.com

## Contributing

See the [Contributing](CONTRIBUTING.md) guide for details.


## License

This project is licensed under the [MIT License](LICENSE.md).
