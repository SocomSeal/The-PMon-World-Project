# HNS New Bark sheet, Route 29 only. Keep the shared database unchanged.
module Route29Terrain
  def animate_tile(x, y, layer, instructions, *args)
    # These grass variants have no adjacent rustle frame. The next tile
    # after ordinary grass is an opaque, high-priority tree crown.
    if @map_id == 23 && tileset_id == 101 && instructions == [[0, 1], [4, 0]]
      return if (395..397).include?(data[x, y, layer])
    end
    super
  end

  def setup(map_id)
    result = super
    apply_route29_terrain
    result
  end

  def updateTileset
    result = super
    apply_route29_terrain
    result
  end

  private

  def apply_route29_terrain
    return unless @map_id == 23 && tileset_id == 101
    # Copy the two tables locally, including when an older save is reloaded.
    @passages = @passages.clone
    @terrain_tags = @terrain_tags.clone
    # Grass-backed crowns contain opaque ground. Block entry without
    # drawing the entire square over the player. Tile 397 is normal grass.
    [395, 396].each { |tile| @passages[tile] = 15 }
    # Destination is checked in reverse. Permit entry from the high side.
    # Leave the bottom corners solid where two ledges meet.
    { 515 => 11, 517 => 11, 516 => 13, 518 => 13 }.each do |tile, mask|
      @terrain_tags[tile] = 1
      @passages[tile] = mask
    end
    [519, 560, 561].each do |tile|
      @terrain_tags[tile] = 1
      @passages[tile] = 7  # Enter from north only. Engine checks landing.
    end
  end
end

Game_Map.prepend(Route29Terrain)
