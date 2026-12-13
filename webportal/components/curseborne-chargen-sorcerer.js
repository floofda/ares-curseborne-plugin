import { A } from '@ember/array';
import { computed } from '@ember/object';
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
        this.cg_lists.template_info.spells,
      ).reduce((a, n) => (a += n), 0);
      this.set('cg_sheet.spells', A(Array(total).fill({ name: '' })));
    }
    
    this.set(
      'spells_list',
      this.cg_lists.spells
        .filter(
          (c) =>
            c.group === this.cg_lists.template_info.spell_group ||
            (c.attunements.includes(this.cg_sheet.classifications.primary)) ||
            (c.attunements.includes(this.cg_sheet.template)),
        )
        .map((c) => c.name),
    );
    const spells = [];
    for (let i = 0; i < this.cg_lists.template_info.spells; i++) {
      spells.push({ type: 'spell', options: this.spells_list });
    }
    this.set('spells', A(spells));
    console.log();
  },
  
  validateChar() {},
  actions: {
    setSpell(index, spell) {
      const selected = this.cg_lists.spells.find(
        (a) => a.name === spell,
      );
      this.set(`spells.${index}.selected`, selected);
      this.set(`cg_sheet.spells.${index}`, selected);
    },
  },
});
