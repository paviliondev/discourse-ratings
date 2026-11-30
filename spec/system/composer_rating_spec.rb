# frozen_string_literal: true

RSpec.describe "Composer rating" do
  fab!(:user) { Fabricate(:user, refresh_auto_groups: true) }
  fab!(:category)
  fab!(:topic) { Fabricate(:topic, category: category) }
  fab!(:first_post) { Fabricate(:post, topic: topic) }

  let(:topic_page) { PageObjects::Pages::Topic.new }
  let(:composer) { PageObjects::Components::Composer.new }
  let(:rating) { "#reply-control .rating-container" }

  before do
    enable_current_plugin
    DiscourseRatings::RatingType.create("fun", "Fun")
    DiscourseRatings::Object.create("category", category.rating_key, ["fun"])
    sign_in(user)
  end

  def star(value)
    find("#{rating} .star-rating input[value='#{value}']", visible: :all)
  end

  def saved_rating(post)
    JSON.parse(post.reload.custom_fields["rating_fun"])
  end

  def rated_post(value:, weight:)
    Fabricate(:post, topic: topic, user: user).tap do |post|
      DiscourseRatings::Rating.build_and_set(post, [{ type: "fun", value: value, weight: weight }])
      post.save_custom_fields(true)
    end
  end

  it "rates a reply by clicking a star" do
    topic_page.visit_topic(topic)
    topic_page.click_reply_button

    expect(page).to have_no_css("#{rating} input[type='checkbox']")
    expect(page).to have_no_css("#{rating} .star-rating input:checked", visible: :all)
    expect(page).to have_no_css("#{rating} .clear-rating")

    star(4).click

    expect(page).to have_css("#{rating} .star-rating input:checked", count: 4, visible: :all)
    expect(page).to have_css("#{rating} .clear-rating")

    composer.fill_content("This game is a lot of fun to play")
    composer.submit

    expect(topic_page).to have_post_number(2)
    expect(saved_rating(topic.posts.last)).to include("value" => 4.0, "weight" => 1)
  end

  it "clears a selected rating" do
    topic_page.visit_topic(topic)
    topic_page.click_reply_button

    star(3).click
    find("#{rating} .clear-rating").click

    expect(page).to have_no_css("#{rating} .star-rating input:checked", visible: :all)
    expect(page).to have_no_css("#{rating} .clear-rating")

    composer.fill_content("Posting without a rating this time")
    composer.submit

    expect(topic_page).to have_post_number(2)
    expect(saved_rating(topic.posts.last)).to include("weight" => 0)
  end

  it "edits a post with an included rating" do
    post = rated_post(value: 3, weight: 1)

    topic_page.visit_topic(topic)
    topic_page.click_post_action_button(post, :edit)

    expect(page).to have_css("#{rating} .star-rating input:checked", count: 3, visible: :all)
    expect(page).to have_css("#{rating} .clear-rating")

    find("#{rating} .clear-rating").click
    composer.submit

    expect(composer).to be_closed
    try_until_success { expect(saved_rating(post)).to include("weight" => 0) }
  end

  it "edits a post with an excluded rating" do
    post = rated_post(value: 3, weight: 0)

    topic_page.visit_topic(topic)
    topic_page.click_post_action_button(post, :edit)

    expect(page).to have_no_css("#{rating} .star-rating input:checked", visible: :all)
    expect(page).to have_no_css("#{rating} .clear-rating")

    star(5).click
    composer.submit

    expect(composer).to be_closed
    try_until_success { expect(saved_rating(post)).to include("value" => 5.0, "weight" => 1) }
  end
end
