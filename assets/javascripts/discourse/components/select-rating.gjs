import Component from "@glimmer/component";
import { action, set } from "@ember/object";
import DButton from "discourse/ui-kit/d-button";
import { i18n } from "discourse-i18n";
import StarRating from "./star-rating";

export default class SelectRating extends Component {
  get value() {
    return this.args.rating.include ? this.args.rating.value : 0;
  }

  @action
  triggerUpdateRating(value) {
    set(this.args.rating, "value", value);
    set(this.args.rating, "include", true);
    this.args.updateRating(this.args.rating);
  }

  @action
  clearRating() {
    set(this.args.rating, "value", 0);
    set(this.args.rating, "include", false);
    this.args.updateRating(this.args.rating);
  }

  <template>
    <div class="rating-container">
      <span>
        {{#if @rating.typeName}}
          {{@rating.typeName}}
        {{else}}
          {{i18n "composer.your_rating"}}
        {{/if}}
      </span>

      <StarRating
        @enabled={{true}}
        @rating={{this.value}}
        @onChange={{this.triggerUpdateRating}}
      />

      {{#if @rating.include}}
        <DButton
          @action={{this.clearRating}}
          @icon="xmark"
          @title="composer.clear_rating"
          class="btn-transparent btn-small clear-rating"
        />
      {{/if}}
    </div>
  </template>
}
