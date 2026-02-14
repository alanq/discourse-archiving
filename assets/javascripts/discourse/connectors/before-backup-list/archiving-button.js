import Component from "@glimmer/component";
import { action } from "@ember/object";
import { ajax } from "discourse/lib/ajax";

export default class PluginsDiscourseArchiving extends Component {
  @action
  startArchiving() {
    // This is what runs when the button is clicked
    ajax("/admin/archive_processes", {
      type: "POST",
    }).then(() => {
      // handle success
    });
  }
}
