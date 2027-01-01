import Route from '@ember/routing/route';
import { service } from '@ember/service';

import type RouterService from '@ember/routing/router-service';

export default class IndexRoute extends Route {
  @service accessor router!: RouterService;

  beforeModel() {
    this.router.transitionTo(`/1-introduction/1-basics`);
  }
}
