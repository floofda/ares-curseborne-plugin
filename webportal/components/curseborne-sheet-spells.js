import Component from '@ember/component';

export default Component.extend({
  init() {
    this._super(...arguments);
    this.set('fields', {
      category: 'Category',
      group: 'Group',
      attunements: 'Attunements',
      cost: 'Cost',
    });
    this.set(
      'abilities',
      this.sheet.abilities
        .filter((a) => a.type === 'Spell')
        .map((a) => {
          const spell = { ...a.data };
          return spell;
        }),
    );
  },
});
