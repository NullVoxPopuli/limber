# RemoteData

`RemoteData` is a utility `Resource` from [ember-resources][gh-resources]
that provides an easy way to interact with [`fetch`][mdn-fetch]
with a pre-wired [`AbortController`][mdn-AbortController].

In this example, the fetching of data from the [StarWars API][swapi] occurs
automatically based on changes to the URL.
You may change the `id` of the Person to fetch from the StarWars API.

```gjs live
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';

import { RemoteData } from 'reactiveweb/remote-data';

const urlFor = (id) => `https://swapi.tech/api/people/${id}`;

const Person = <template>
  {{#let (RemoteData (urlFor @id)) as |request|}}
    {{#if request.isLoading}}
      ... loading {{@id}} ...
    {{else if request.value}}
      {{request.value.result.properties.name}}
    {{/if}}
  {{/let}}
</template>

export default class Demo extends Component {
  @tracked id = 51;
  updateId = (event) => this.id = event.target.value;

  <template>
    <div style="display: grid; gap: 1rem; padding: 1rem; border: 1px solid">
        <Person @id={{this.id}} />

        <label>
            Person ID
            <input
                type='number'
                style='padding: 0.5rem 0.75rem; border: 1px solid'
                value={{this.id}}
                {{on 'input' this.updateId}}>
        </label>
    </div>
  </template>
}
```

Docs for `RemoteData` can [be found here][docs-remote-data].
Information about how Resources fit in to the next edition of Ember can be [found here][polaris-reactivity]

[gh-resources]: https://github.com/nullvoxpopuli/ember-resources
[mdn-fetch]: https://developer.mozilla.org/en-US/docs/Web/API/Fetch_API/Using_Fetch
[mdn-AbortController]: https://developer.mozilla.org/en-US/docs/Web/API/AbortController
[docs-remote-data]: https://ember-resources.pages.dev/modules/util_remote_data
[polaris-reactivity]: https://wycats.github.io/polaris-sketchwork/reactivity.html
[swapi]: https://swapi.tech/
