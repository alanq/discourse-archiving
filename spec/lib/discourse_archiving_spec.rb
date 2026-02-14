require 'rails_helper'

describe DiscourseArchiveManager do
  describe "Try it" do
    it "Archive" do
      expect(described_class.call).to be nil
    end
  end
end
