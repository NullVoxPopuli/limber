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
