# frozen_string_literal: true

RSpec.describe "Admin rating objects" do
  fab!(:admin)
  fab!(:category_1) { Fabricate(:category, name: "Board games") }
  fab!(:category_2) { Fabricate(:category, name: "Card games") }

  let(:list) { ".admin-ratings-list.category" }

  before do
    enable_current_plugin
    DiscourseRatings::RatingType.create("fun", "Fun")
    sign_in(admin)
  end

  def row(index)
    "#{list} tr.rating-object:nth-child(#{index})"
  end

  def fill_row(index, category)
    PageObjects::Components::SelectKit
      .new("#{row(index)} .category-chooser")
      .tap do |chooser|
        chooser.expand
        chooser.select_row_by_value(category.id)
      end
    PageObjects::Components::SelectKit
      .new("#{row(index)} .multi-select")
      .tap do |types|
        types.expand
        types.select_row_by_value("fun")
        types.collapse
      end
  end

  it "adds, saves and discards new category rows" do
    visit("/admin/plugins/ratings")

    find("#{list} .admin-ratings-list-controls .btn").click
    find("#{list} .admin-ratings-list-controls .btn").click
    expect(page).to have_css("#{list} tr.rating-object", count: 2)

    fill_row(1, category_1)
    fill_row(2, category_2)

    find("#{row(1)} .btn-primary").click

    expect(page).to have_css("#{list} tr.rating-object .badge-category", text: "Board games")
    expect(page).to have_css("#{list} tr.rating-object", count: 2)
    expect(page).to have_css("#{list} tr.rating-object .category-chooser", count: 1)
    expect(page).to have_css(
      "#{list} tr.rating-object .btn-primary:not([disabled])",
      count: 1,
      text: "Add",
    )

    find("#{list} tr.rating-object:has(.category-chooser) .btn:not(.btn-primary)").click
    expect(page).to have_css("#{list} tr.rating-object", count: 1)
    expect(DiscourseRatings::Object.get("category", "board-games")).to eq(["fun"])
  end

  it "updates and destroys saved category rows" do
    DiscourseRatings::RatingType.create("skill", "Skill")
    DiscourseRatings::Object.create("category", "board-games", ["fun"])

    visit("/admin/plugins/ratings")

    PageObjects::Components::SelectKit
      .new("#{row(1)} .multi-select")
      .tap do |types|
        types.expand
        types.select_row_by_value("skill")
        types.collapse
      end
    find("#{row(1)} .btn-primary").click

    expect(page).to have_css("#{row(1)} .btn-primary[disabled]")
    expect(DiscourseRatings::Object.get("category", "board-games")).to eq(%w[fun skill])

    find("#{row(1)} .btn:not(.btn-primary)").click

    expect(page).to have_no_css("#{list} tr.rating-object")
    expect(DiscourseRatings::Object.get("category", "board-games")).to eq([])
  end
end
