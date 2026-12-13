import { A } from '@ember/array';
import Component from '@ember/component';
import { inject as service } from '@ember/service';

export default Component.extend({
  tagName: '',
  flashMessages: service(),
  gameApi: service(),
  didInsertElement() {
    this._super(...arguments);

    if (!this.cg_sheet.spells) {
      const total = Object.values(
        this.cg_lists.template_info.spells
      ).reduce((a, n) => (a += n),0);
      this.set('cg_sheet.spells', A(Array(total).fill({ name: '' })));
    }

    const spells = [];
    for (const [t, c] of Object.entries(
      this.cg_lists.template_info.spells,
    )) {
      for (let i = 0; i < c; i++) {
        spells.push({ type: t, options: this[`${t}Spells`] });
      }
    }
    this.set('spells', A(spells));
  },

  validateChar() {},
  actions: {
    setSpell(index, spell) {
      const selected = this.cg_lists.spells.find((a) => a.name === spell);
      this.set(`spells.${index}.selected`, selected);
      this.set(`cg_sheet.spells.${index}`, selected);
    },
  },
});
