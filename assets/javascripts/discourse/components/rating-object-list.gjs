import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { action, set } from "@ember/object";
import DButton from "discourse/ui-kit/d-button";
import dLoadingSpinner from "discourse/ui-kit/helpers/d-loading-spinner";
import { i18n } from "discourse-i18n";
import RatingObject from "../models/rating-object";
import RatingObjectItem from "./rating-object-item";

export default class RatingObjectList extends Component {
  @tracked loading = false;
  @tracked newObjects = [];

  get objects() {
    return [...(this.args.objects ?? []), ...this.newObjects];
  }

  get hasObjects() {
    return this.objects.length > 0;
  }

  get title() {
    return i18n(`admin.ratings.${this.args.objectType}.title`);
  }

  get nameLabel() {
    return i18n(`admin.ratings.${this.args.objectType}.name`);
  }

  get noneLabel() {
    return i18n(`admin.ratings.${this.args.objectType}.none`);
  }

  @action
  newObject() {
    this.newObjects = [
      ...this.newObjects,
      { name: "", types: [], isNew: true },
    ];
  }

  @action
  async addObject(obj) {
    let data = {
      name: obj.name,
      types: obj.types,
      type: this.args.objectType,
    };

    this.loading = true;
    try {
      const result = await RatingObject.add(data);
      if (result?.success) {
        await this.args.refresh();
        this.#discardNewObject(obj);
      } else {
        set(obj, "hasError", true);
      }
    } finally {
      this.loading = false;
    }
  }

  @action
  async updateObject(obj) {
    let data = {
      name: obj.name,
      types: obj.types,
    };
    this.loading = true;
    try {
      const result = await RatingObject.update(this.args.objectType, data);
      if (result?.success) {
        await this.args.refresh();
      } else {
        set(obj, "hasError", true);
      }
    } finally {
      this.loading = false;
    }
  }

  @action
  async destroyObject(obj) {
    if (obj.isNew) {
      this.#discardNewObject(obj);
    } else {
      let data = {
        name: obj.name,
      };

      this.loading = true;
      try {
        const result = await RatingObject.destroy(this.args.objectType, data);
        if (result?.success) {
          await this.args.refresh();
        } else {
          set(obj, "hasError", true);
        }
      } finally {
        this.loading = false;
      }
    }
  }

  #discardNewObject(obj) {
    this.newObjects = this.newObjects.filter((o) => o !== obj);
  }

  <template>
    <div class="object-types admin-ratings-list {{@objectType}}">
      <h3>{{this.title}}</h3>

      {{#if this.loading}}
        {{dLoadingSpinner}}
      {{else}}
        {{#if this.hasObjects}}
          <table>
            <thead>
              <tr>
                <th>{{this.nameLabel}}</th>
                <th>{{i18n "admin.ratings.type.title"}}</th>
              </tr>
            </thead>
            <tbody>
              {{#each this.objects as |object|}}
                <RatingObjectItem
                  @object={{object}}
                  @objects={{this.objects}}
                  @objectType={{@objectType}}
                  @ratingTypes={{@ratingTypes}}
                  @addObject={{this.addObject}}
                  @updateObject={{this.updateObject}}
                  @destroyObject={{this.destroyObject}}
                />
              {{/each}}
            </tbody>
          </table>
        {{else}}
          {{this.noneLabel}}
        {{/if}}
      {{/if}}

      <div class="admin-ratings-list-controls">
        <DButton
          @action={{this.newObject}}
          @label="admin.ratings.type.new"
          @icon="plus"
        />
      </div>
    </div>
  </template>
}
