import type {
  HealthComponent,
  HealthProbe,
} from '../../../src/integrations/health/health-probe.ts';

/** A probe whose component is up until the test takes it down, or makes it hang. */
export class FakeHealthProbe implements HealthProbe {
  readonly component: HealthComponent;
  state: 'up' | 'down' | 'hanging' = 'up';

  constructor(component: HealthComponent) {
    this.component = component;
  }

  check(): Promise<void> {
    switch (this.state) {
      case 'up':
        return Promise.resolve();
      case 'down':
        return Promise.reject(new Error(`${this.component} is down`));
      case 'hanging':
        return new Promise(() => undefined);
    }
  }
}
