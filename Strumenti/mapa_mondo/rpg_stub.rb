# Stub minimi per leggere/scrivere i .rxdata di RPG Maker XP fuori dal gioco
class Table
  attr_accessor :xsize,:ysize,:zsize,:data
  def initialize(x,y=1,z=1); @xsize,@ysize,@zsize=x,y,z; @data=Array.new(x*y*z,0); end
  def [](x,y=0,z=0); @data[x+y*@xsize+z*@xsize*@ysize]; end
  def []=(*a); v=a.pop; x,y,z=a; y||=0; z||=0; @data[x+y*@xsize+z*@xsize*@ysize]=v; end
  def self._load(s)
    dim,x,y,z,n=s[0,20].unpack("l5"); t=Table.new(x,y,z); t.data=s[20,n*2].unpack("s*"); t
  end
  def _dump(_l=-1)
    dim = @zsize>1 ? 3 : (@ysize>1 ? 2 : 1)
    [dim,@xsize,@ysize,@zsize,@data.size].pack("l5")+@data.pack("s*")
  end
  def resize(x,y=1,z=1); n=Table.new(x,y,z); [x,@xsize].min.times{|i|[y,@ysize].min.times{|j|[z,@zsize].min.times{|k|n[i,j,k]=self[i,j,k]}}}; @xsize,@ysize,@zsize,@data=x,y,z,n.data; end
end
class Color; attr_accessor :r,:g,:b,:a; def initialize(r=0,g=0,b=0,a=255);@r,@g,@b,@a=r,g,b,a;end
  def self._load(s); Color.new(*s.unpack("d4")); end; def _dump(_l=-1);[@r,@g,@b,@a].pack("d4");end; end
class Tone; attr_accessor :r,:g,:b,:a; def initialize(r=0,g=0,b=0,a=0);@r,@g,@b,@a=r,g,b,a;end
  def self._load(s); Tone.new(*s.unpack("d4")); end; def _dump(_l=-1);[@r,@g,@b,@a].pack("d4");end; end
module RPG
  class Map; attr_accessor :tileset_id,:width,:height,:autoplay_bgm,:bgm,:autoplay_bgs,:bgs,:encounter_list,:encounter_step,:data,:events
    def initialize(w,h);@tileset_id=1;@width=w;@height=h;@autoplay_bgm=false;@bgm=AudioFile.new;@autoplay_bgs=false;@bgs=AudioFile.new("",80);@encounter_list=[];@encounter_step=30;@data=Table.new(w,h,3);@events={};end;end
  class MapInfo; attr_accessor :name,:parent_id,:order,:expanded,:scroll_x,:scroll_y
    def initialize;@name="";@parent_id=0;@order=0;@expanded=false;@scroll_x=0;@scroll_y=0;end;end
  class Event; attr_accessor :id,:name,:x,:y,:pages
    def initialize(x,y);@id=0;@name="";@x=x;@y=y;@pages=[Page.new];end
    class Page; attr_accessor :condition,:graphic,:move_type,:move_speed,:move_frequency,:move_route,:walk_anime,:step_anime,:direction_fix,:through,:always_on_top,:trigger,:list
      def initialize;@condition=Condition.new;@graphic=Graphic.new;@move_type=0;@move_speed=3;@move_frequency=3;@move_route=RPG::MoveRoute.new;@walk_anime=true;@step_anime=false;@direction_fix=false;@through=false;@always_on_top=false;@trigger=0;@list=[RPG::EventCommand.new];end
      class Condition; attr_accessor :switch1_valid,:switch2_valid,:variable_valid,:self_switch_valid,:switch1_id,:switch2_id,:variable_id,:variable_value,:self_switch_ch
        def initialize;@switch1_valid=false;@switch2_valid=false;@variable_valid=false;@self_switch_valid=false;@switch1_id=1;@switch2_id=1;@variable_id=1;@variable_value=0;@self_switch_ch="A";end;end
      class Graphic; attr_accessor :tile_id,:character_name,:character_hue,:direction,:pattern,:opacity,:blend_type
        def initialize;@tile_id=0;@character_name="";@character_hue=0;@direction=2;@pattern=0;@opacity=255;@blend_type=0;end;end
    end
  end
  class EventCommand; attr_accessor :code,:indent,:parameters; def initialize(c=0,i=0,p=[]);@code=c;@indent=i;@parameters=p;end;end
  class MoveRoute; attr_accessor :repeat,:skippable,:list; def initialize;@repeat=true;@skippable=false;@list=[RPG::MoveCommand.new];end;end
  class MoveCommand; attr_accessor :code,:parameters; def initialize(c=0,p=[]);@code=c;@parameters=p;end;end
  class AudioFile; attr_accessor :name,:volume,:pitch; def initialize(n="",v=100,p=100);@name=n;@volume=v;@pitch=p;end;end
  class Tileset; attr_accessor :id,:name,:tileset_name,:autotile_names,:panorama_name,:panorama_hue,:fog_name,:fog_hue,:fog_opacity,:fog_blend_type,:fog_zoom,:fog_sx,:fog_sy,:battleback_name,:passages,:priorities,:terrain_tags; end
  class CommonEvent; attr_accessor :id,:name,:trigger,:switch_id,:list; end
  class System; attr_accessor :magic_number,:party_members,:elements,:switches,:variables,:windowskin_name,:title_name,:gameover_name,:battle_transition,:title_bgm,:battle_bgm,:battle_end_me,:gameover_me,:cursor_se,:decision_se,:cancel_se,:buzzer_se,:equip_se,:shop_se,:save_se,:load_se,:battle_start_se,:escape_se,:actor_collapse_se,:enemy_collapse_se,:words,:test_battlers,:test_troop_id,:start_map_id,:start_x,:start_y,:battleback_name,:battler_name,:battler_hue,:edit_map_id
    class Words; end; class TestBattler; end; end
end
def carica(f); Marshal.load(File.binread(f)); end
def salva(f,o); File.binwrite(f, Marshal.dump(o)); end
