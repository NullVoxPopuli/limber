import { tracked } from '@glimmer/tracking';

const myName = tracked('there');
const handleInput = (event) => myName.value = event.target.value;

const NameInput = <template>
  <label>
    Name
    <input
      style="border: 1px solid"
      value="there"
      {{on "input" handleInput}}
    />
  </label>
</template>;


const Greeting = <template>
  Hello, {{@name}}!
</template>;

<template>
  <NameInput /><br>

  <Greeting @name={{myName.value}} />
</template>
