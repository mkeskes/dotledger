module Taggable
  def tags
    Tag.where(id: tag_ids)
  end

  def tags=(tag_list)
    if tag_list.is_a? Array
      self.tag_ids = tag_ids_from_array(tag_list)
    elsif tag_list.is_a? String
      self.tag_ids = Tag.tags_from_string(tag_list).map(&:id)
    else
      fail StandardError, 'unknown tag list'
    end
  end

  def tag_list
    tags.pluck(:name)
  end

  def tag_list=(tag_list)
    normalized_tag_list = Array(tag_list).join(', ')
    self.tag_ids = Tag.tags_from_string(normalized_tag_list).map(&:id)
  end

  private

  def tag_ids_from_array(tag_list)
    return [] if tag_list.empty?

    if tag_list.all? { |tag| tag.respond_to?(:id) }
      tag_list.map(&:id)
    elsif tag_list.all? { |tag| tag.is_a?(String) }
      Tag.tags_from_string(tag_list.join(', ')).map(&:id)
    elsif tag_list.all? { |tag| tag.to_s =~ /\A\d+\z/ }
      tag_list.map(&:to_i)
    else
      fail StandardError, 'unknown tag list'
    end
  end
end
