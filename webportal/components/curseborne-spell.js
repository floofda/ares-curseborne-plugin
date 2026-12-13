import Component from '@ember/component';

export default Component.extend({
  didReceiveAttrs() {
    if (this.spell.data) {
      this.set('spell_data', { ...this.spell.data });
    } else {
      this.set('spell_data', { ...this.spell });
    }
  },
});
