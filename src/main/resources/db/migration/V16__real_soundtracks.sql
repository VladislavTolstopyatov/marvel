-- ============================================================================
-- V16: реальные трек-листы саундтреков с ostmusic.org — на каждый фильм 5-6
-- треков с реальными названиями и длительностями, аудио — прямые mp3 сайта
-- (external URL, GET /api/media/{id}/content отдаёт 302, плеер проигрывает
-- целиком). Фильмы без альбома на сайте оставили прежние треки.
-- Сгенерировано скриптом scripts/rebuild-soundtracks.mjs.
-- ============================================================================

insert into media_objects (bucket, object_key, mime_type, size_bytes) values
    ('external', 'https://www.ostmusic.org/sound/track/iron_man_2/01.%20Ivan''s%20Metamorphosis.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/iron_man_2/02.%20House%20Fight%20V1.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/iron_man_2/03.%20Making%20Pepper%20CEO.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/iron_man_2/04.%20Senate%20-%20Ivan%20Creates%20Drones.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/iron_man_2/05.%20Make%20Way%20for%20Tomorrow%20-%20Expo%20Version.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/iron_man_2/06.%20Rhodey%20Dons%20Suit.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/iron_man_3/01.%20Iron%20Man%203.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/iron_man_3/02.%20War%20Machine.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/iron_man_3/03.%20Attack%20on%2010880%20Malibu%20Point.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/iron_man_3/04.%20Isolation.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/iron_man_3/05.%20Dive%20Bombers.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/iron_man_3/06.%20New%20Beginnings.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/guardians_of_the_galaxy/01.%20Blue%20Swede%20-%20Hooked%20On%20A%20Feeling.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/guardians_of_the_galaxy/02.%20The%20Raspberries%20-%20Go%20All%20The%20Way.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/guardians_of_the_galaxy/03.%20Norman%20Greenbaum%20-%20Spirit%20In%20The%20Sky.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/guardians_of_the_galaxy/04.%20David%20Bowie%20-%20Moonage%20Daydream.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/guardians_of_the_galaxy/05.%20Elvin%20Bishop%20-%20Fooled%20Around%20And%20Fell%20In%20Love.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/guardians_of_the_galaxy/06.%2010cc%20-%20I''m%20Not%20In%20Love.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/thor_ragnarok/_01.%20Ragnarok%20Suite.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/thor_ragnarok/_02.%20Running%20Short%20on%20Options.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/thor_ragnarok/_03.%20Thor%20Ragnarok.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/thor_ragnarok/_04.%20Weird%20Things%20Happen.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/thor_ragnarok/_05.%20Twilight%20of%20the%20Gods.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/thor_ragnarok/_06.%20Hela%20vs.%20Asgard.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/black_panther/01.%20Wakanda%20Origins.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/black_panther/02.%20Royal%20Talon%20Fighter.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/black_panther/03.%20Wakanda.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/black_panther/04.%20Warrior%20Falls.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/black_panther/05.%20The%20Jabari.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/black_panther/06.%20Waterfall%20Fight.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/avengers_infinity_war/01.%20The%20Avengers.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/avengers_infinity_war/02.%20Travel%20Delays%20(Extended).mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/avengers_infinity_war/03.%20Undying%20Fidelity.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/avengers_infinity_war/04.%20No%20More%20Surprises.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/avengers_infinity_war/05.%20He%20Won''t%20Come%20Out%20(Extended).mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/avengers_infinity_war/06.%20Field%20Trip.mp3', 'audio/mpeg', 0),
    ('external', 'http://www.ostmusic.org/sound/track/ant-man_and_the_wasp/01.%20It%20Ain''t%20Over%20Till%20the%20Wasp%20Lady%20Stings.mp3', 'audio/mpeg', 0),
    ('external', 'http://www.ostmusic.org/sound/track/ant-man_and_the_wasp/02.%20Prologue.mp3', 'audio/mpeg', 0),
    ('external', 'http://www.ostmusic.org/sound/track/ant-man_and_the_wasp/03.%20Ghost%20in%20the%20Machine.mp3', 'audio/mpeg', 0),
    ('external', 'http://www.ostmusic.org/sound/track/ant-man_and_the_wasp/04.%20World''s%20Greatest%20Grandma.mp3', 'audio/mpeg', 0),
    ('external', 'http://www.ostmusic.org/sound/track/ant-man_and_the_wasp/05.%20A%20Little%20Nudge.mp3', 'audio/mpeg', 0),
    ('external', 'http://www.ostmusic.org/sound/track/ant-man_and_the_wasp/06.%20Feds.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/captain_marvel/01.%20Captain%20Marvel.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/captain_marvel/02.%20Waking%20Up.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/captain_marvel/03.%20Boarding%20the%20Train.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/captain_marvel/04.%20Why%20Do%20You%20Fight.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/captain_marvel/05.%20Let-s%20Bring%20Him%20Home.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/captain_marvel/06.%20Entering%20Enemy%20Territory.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/avengers_endgame/01.%20Alan%20Silvestri%20-%20Totally%20Fine.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/avengers_endgame/02.%20Alan%20Silvestri%20-%20Arrival.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/avengers_endgame/03.%20Alan%20Silvestri%20-%20No%20Trust.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/avengers_endgame/04.%20Alan%20Silvestri%20-%20Where%20Are%20They.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/avengers_endgame/05.%20Alan%20Silvestri%20-%20Becoming%20Whole%20Again.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/avengers_endgame/06.%20Alan%20Silvestri%20-%20I%20Figured%20It%20Out.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/spider_man_far_from_home/01.%20Far%20From%20Home%20Suite%20Home.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/spider_man_far_from_home/02.%20It''s%20Perfect.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/spider_man_far_from_home/03.%20World''s%20Worst%20Water%20Feature.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/spider_man_far_from_home/04.%20Multiple%20Realities.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/spider_man_far_from_home/05.%20Brad%20to%20the%20Drone.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/spider_man_far_from_home/06.%20Change%20of%20Plans.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/black_widow/01.%20Natashas%20Lullaby.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/black_widow/02.%20Latrodectus.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/black_widow/03.%20Fireflies.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/black_widow/04.%20The%20Pursuit.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/black_widow/05.%20The%20First%20Bite%20Is%20The%20Deepest.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/black_widow/06.%20Last%20Glimmer.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/shang-chi_and_the_legend_of_the_ten_rings/01.%20Xu%20Shang-Chi.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/shang-chi_and_the_legend_of_the_ten_rings/02.%20Your%20Father.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/shang-chi_and_the_legend_of_the_ten_rings/03.%20The%20Bamboo%20Spring.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/shang-chi_and_the_legend_of_the_ten_rings/04.%20Your%20Mother.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/shang-chi_and_the_legend_of_the_ten_rings/05.%20Training.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/shang-chi_and_the_legend_of_the_ten_rings/06.%20Brother%20and%20Sister.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/eternals/01.%20Eternals%20Theme.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/eternals/02.%20It%20Is%20Time.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/eternals/03.%20Mission.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/eternals/04.%20Somewhere%20in%20Time.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/eternals/05.%20The%20Domo.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/eternals/06.%20Joie%20De%20Vivre.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/spider_man_no_way_home/01.%20Titles.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/spider_man_no_way_home/02.%20Opening%20Scene.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/spider_man_no_way_home/03.%20Peter%20Parker%20is%20Spider-Man.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/spider_man_no_way_home/04.%20Downbeat.%20Price%20of%20Fame.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/spider_man_no_way_home/05.%20Go%20To%20The%20Wizard.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/spider_man_no_way_home/06.%20Casting%20the%20Spell.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/doctor_strange_in_the_multiverse_of_madness/01.%20Multiverse%20of%20Madness.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/doctor_strange_in_the_multiverse_of_madness/02.%20On%20the%20Run.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/doctor_strange_in_the_multiverse_of_madness/03.%20Strange%20Awakens.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/doctor_strange_in_the_multiverse_of_madness/04.%20The%20Apple%20Orchard.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/doctor_strange_in_the_multiverse_of_madness/05.%20Are%20You%20Happy.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/doctor_strange_in_the_multiverse_of_madness/06.%20Gargantos.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/thor_love_and_thunder/01.%20Mamas%20Got%20a%20Brand%20New%20Hammer.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/thor_love_and_thunder/02.%20Just%20Desert.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/thor_love_and_thunder/03.%20Indigarr%20with%20the%20Diva.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/thor_love_and_thunder/04.%20The%20Not%20Ready%20for%20New%20Asgard%20Players.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/thor_love_and_thunder/05.%20See%20Jane%20Thor.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/thor_love_and_thunder/06.%20Distressed%20Out.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/black_panther_wakanda_forever/01.%20Lift%20Me%20Up.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/black_panther_wakanda_forever/02.%20Love%20Loyalty%20(Believe).mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/black_panther_wakanda_forever/03.%20Alone.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/black_panther_wakanda_forever/04.%20No%20Woman%20No%20Cry.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/black_panther_wakanda_forever/05.%20Arboles%20Bajo%20El%20Mar.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/black_panther_wakanda_forever/06.%20Con%20La%20Brisa.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/ant-man_and_the_wasp_quantumania/01.%20Theme%20from%20Quantumania.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/ant-man_and_the_wasp_quantumania/02.%20We%20Should%20Be%20Dead.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/ant-man_and_the_wasp_quantumania/03.%20What%20Is%20This%20Place.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/ant-man_and_the_wasp_quantumania/04.%20Skies%20of%20Axia.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/ant-man_and_the_wasp_quantumania/05.%20The%20Hunter.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/ant-man_and_the_wasp_quantumania/06.%20Fifty%20Shades%20of%20Kang.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/guardians_of_the_galaxy_volume_3/01.%20Radiohead%20-%20Creep%20(Acoustic).mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/guardians_of_the_galaxy_volume_3/02.%20Heart%20-%20Crazy%20On%20You.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/guardians_of_the_galaxy_volume_3/03.%20Rainbow%20-%20Since%20You%20Been%20Gone.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/guardians_of_the_galaxy_volume_3/04.%20Spacehog%20-%20In%20the%20Meantime.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/guardians_of_the_galaxy_volume_3/05.%20Earth%20Wind%20Fire%20-%20Reasons.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/guardians_of_the_galaxy_volume_3/06.%20The%20Flaming%20Lips%20-%20Do%20You%20Realize.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/deadpool_and_wolverine/01.%20Only%20You%20(Re-Recorded).mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/deadpool_and_wolverine/02.%20Bye%20Bye%20Bye.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/deadpool_and_wolverine/03.%20Angel%20Of%20The%20Morning.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/deadpool_and_wolverine/04.%20SLASH.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/deadpool_and_wolverine/05.%20Glamorous.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/deadpool_and_wolverine/06.%20Iris.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/captain_america_brave_new_world/01.%20Captain%20America%20Brave%20New%20World%20Main%20Title.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/captain_america_brave_new_world/02.%20Brave%20New%20World.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/captain_america_brave_new_world/03.%20President%20Ross.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/captain_america_brave_new_world/04.%20Courtyard.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/captain_america_brave_new_world/05.%20Hostages%20Saved.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/captain_america_brave_new_world/06.%20Aftermath.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/thunderbolts/01.%20Theres%20Something%20Wrong%20With%20Me.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/thunderbolts/02.%20I%20Needed%20That%20Face.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/thunderbolts/03.%20The%20Light%20Inside%20You%20Is%20Dim.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/thunderbolts/04.%20Last%20Assignment.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/thunderbolts/05.%20Im%20Not%20Here%20For%20You.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/thunderbolts/06.%20Countdown.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/the_fantastic_four_first_steps/01.%20The%20Fantastic%20Four%20First%20Steps%20Main%20Theme%20Extended%20Version.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/the_fantastic_four_first_steps/02.%20Pregnancy%20Testing%201,%202,%203.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/the_fantastic_four_first_steps/03.%20Fantastic%20Four,%20First%20Cue.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/the_fantastic_four_first_steps/04.%20Herald%20Today,%20Gone%20Tomorrow.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/the_fantastic_four_first_steps/05.%20Out%20to%20Launch.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/the_fantastic_four_first_steps/06.%20A%20Galactus%20Case%20of%20the%20Munchies.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/spider_man_brand_new_day/01.%20Web%20Letter%20Days.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/spider_man_brand_new_day/02.%20A%20Good%20Day%20to%20Dive.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/spider_man_brand_new_day/03.%20Possession%20is%20Nine-Tenths%20of%20the%20Brawl.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/spider_man_brand_new_day/04.%20Whats%20Your%20Damage%20Control.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/spider_man_brand_new_day/05.%20The%20Metzger%20Set.mp3', 'audio/mpeg', 0),
    ('external', 'https://www.ostmusic.org/sound/track/spider_man_brand_new_day/06.%20Ned%20Man%20Walking.mp3', 'audio/mpeg', 0)
on conflict (bucket, object_key) do nothing;

-- iron-man-2: Железный человек 2 (2010, John Debney)
delete from tracks where soundtrack_id = 3;
insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)
select 3, t.title, t.num, t.secs, t.artist, mo.id
from (values
    ('Ivan''s Metamorphosis', 1, 349, 'John Debney', 'https://www.ostmusic.org/sound/track/iron_man_2/01.%20Ivan''s%20Metamorphosis.mp3'),
    ('House Fight V1', 2, 349, 'John Debney', 'https://www.ostmusic.org/sound/track/iron_man_2/02.%20House%20Fight%20V1.mp3'),
    ('Making Pepper CEO', 3, 69, 'John Debney', 'https://www.ostmusic.org/sound/track/iron_man_2/03.%20Making%20Pepper%20CEO.mp3'),
    ('Senate - Ivan Creates Drones', 4, 218, 'John Debney', 'https://www.ostmusic.org/sound/track/iron_man_2/04.%20Senate%20-%20Ivan%20Creates%20Drones.mp3'),
    ('Make Way for Tomorrow - Expo Version', 5, 54, 'John Debney', 'https://www.ostmusic.org/sound/track/iron_man_2/05.%20Make%20Way%20for%20Tomorrow%20-%20Expo%20Version.mp3'),
    ('Rhodey Dons Suit', 6, 57, 'John Debney', 'https://www.ostmusic.org/sound/track/iron_man_2/06.%20Rhodey%20Dons%20Suit.mp3')
) as t(title, num, secs, artist, url)
join media_objects mo on mo.object_key = t.url and mo.bucket = 'external';

-- iron-man-3: Железный человек 3 (2013, Brian Tyler)
delete from tracks where soundtrack_id = 11;
insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)
select 11, t.title, t.num, t.secs, t.artist, mo.id
from (values
    ('Iron Man 3', 1, 143, 'Brian Tyler', 'https://www.ostmusic.org/sound/track/iron_man_3/01.%20Iron%20Man%203.mp3'),
    ('War Machine', 2, 438, 'Brian Tyler', 'https://www.ostmusic.org/sound/track/iron_man_3/02.%20War%20Machine.mp3'),
    ('Attack on 10880 Malibu Point', 3, 275, 'Brian Tyler', 'https://www.ostmusic.org/sound/track/iron_man_3/03.%20Attack%20on%2010880%20Malibu%20Point.mp3'),
    ('Isolation', 4, 120, 'Brian Tyler', 'https://www.ostmusic.org/sound/track/iron_man_3/04.%20Isolation.mp3'),
    ('Dive Bombers', 5, 144, 'Brian Tyler', 'https://www.ostmusic.org/sound/track/iron_man_3/05.%20Dive%20Bombers.mp3'),
    ('New Beginnings', 6, 234, 'Brian Tyler', 'https://www.ostmusic.org/sound/track/iron_man_3/06.%20New%20Beginnings.mp3')
) as t(title, num, secs, artist, url)
join media_objects mo on mo.object_key = t.url and mo.bucket = 'external';

-- guardians-of-the-galaxy: Стражи Галактики (2014, VA)
delete from tracks where soundtrack_id = 15;
insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)
select 15, t.title, t.num, t.secs, t.artist, mo.id
from (values
    ('Blue Swede - Hooked On A Feeling', 1, 174, 'VA', 'https://www.ostmusic.org/sound/track/guardians_of_the_galaxy/01.%20Blue%20Swede%20-%20Hooked%20On%20A%20Feeling.mp3'),
    ('The Raspberries - Go All The Way', 2, 202, 'VA', 'https://www.ostmusic.org/sound/track/guardians_of_the_galaxy/02.%20The%20Raspberries%20-%20Go%20All%20The%20Way.mp3'),
    ('Norman Greenbaum - Spirit In The Sky', 3, 243, 'VA', 'https://www.ostmusic.org/sound/track/guardians_of_the_galaxy/03.%20Norman%20Greenbaum%20-%20Spirit%20In%20The%20Sky.mp3'),
    ('David Bowie - Moonage Daydream', 4, 282, 'VA', 'https://www.ostmusic.org/sound/track/guardians_of_the_galaxy/04.%20David%20Bowie%20-%20Moonage%20Daydream.mp3'),
    ('Elvin Bishop - Fooled Around And Fell In Love', 5, 277, 'VA', 'https://www.ostmusic.org/sound/track/guardians_of_the_galaxy/05.%20Elvin%20Bishop%20-%20Fooled%20Around%20And%20Fell%20In%20Love.mp3'),
    ('10cc - I''m Not In Love', 6, 365, 'VA', 'https://www.ostmusic.org/sound/track/guardians_of_the_galaxy/06.%2010cc%20-%20I''m%20Not%20In%20Love.mp3')
) as t(title, num, secs, artist, url)
join media_objects mo on mo.object_key = t.url and mo.bucket = 'external';

-- thor-ragnarok: Тор: Рагнарёк (2017, Mark Mothersbaugh)
delete from tracks where soundtrack_id = 21;
insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)
select 21, t.title, t.num, t.secs, t.artist, mo.id
from (values
    ('Ragnarok Suite', 1, 533, 'Mark Mothersbaugh', 'https://www.ostmusic.org/sound/track/thor_ragnarok/_01.%20Ragnarok%20Suite.mp3'),
    ('Running Short on Options', 2, 166, 'Mark Mothersbaugh', 'https://www.ostmusic.org/sound/track/thor_ragnarok/_02.%20Running%20Short%20on%20Options.mp3'),
    ('Thor: Ragnarok', 3, 69, 'Mark Mothersbaugh', 'https://www.ostmusic.org/sound/track/thor_ragnarok/_03.%20Thor%20Ragnarok.mp3'),
    ('Weird Things Happen', 4, 106, 'Mark Mothersbaugh', 'https://www.ostmusic.org/sound/track/thor_ragnarok/_04.%20Weird%20Things%20Happen.mp3'),
    ('Twilight of the Gods', 5, 374, 'Mark Mothersbaugh', 'https://www.ostmusic.org/sound/track/thor_ragnarok/_05.%20Twilight%20of%20the%20Gods.mp3'),
    ('Hela vs. Asgard', 6, 270, 'Mark Mothersbaugh', 'https://www.ostmusic.org/sound/track/thor_ragnarok/_06.%20Hela%20vs.%20Asgard.mp3')
) as t(title, num, secs, artist, url)
join media_objects mo on mo.object_key = t.url and mo.bucket = 'external';

-- black-panther: Чёрная Пантера (2018, Ludwig Goransson)
delete from tracks where soundtrack_id = 22;
insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)
select 22, t.title, t.num, t.secs, t.artist, mo.id
from (values
    ('Wakanda Origins', 1, 104, 'Ludwig Goransson', 'https://www.ostmusic.org/sound/track/black_panther/01.%20Wakanda%20Origins.mp3'),
    ('Royal Talon Fighter', 2, 240, 'Ludwig Goransson', 'https://www.ostmusic.org/sound/track/black_panther/02.%20Royal%20Talon%20Fighter.mp3'),
    ('Wakanda', 3, 140, 'Ludwig Goransson', 'https://www.ostmusic.org/sound/track/black_panther/03.%20Wakanda.mp3'),
    ('Warrior Falls', 4, 246, 'Ludwig Goransson', 'https://www.ostmusic.org/sound/track/black_panther/04.%20Warrior%20Falls.mp3'),
    ('The Jabari', 5, 68, 'Ludwig Goransson', 'https://www.ostmusic.org/sound/track/black_panther/05.%20The%20Jabari.mp3'),
    ('Waterfall Fight', 6, 243, 'Ludwig Goransson', 'https://www.ostmusic.org/sound/track/black_panther/06.%20Waterfall%20Fight.mp3')
) as t(title, num, secs, artist, url)
join media_objects mo on mo.object_key = t.url and mo.bucket = 'external';

-- avengers-infinity-war: Мстители: Война бесконечности (2018, Alan Silvestri)
delete from tracks where soundtrack_id = 6;
insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)
select 6, t.title, t.num, t.secs, t.artist, mo.id
from (values
    ('The Avengers', 1, 26, 'Alan Silvestri', 'https://www.ostmusic.org/sound/track/avengers_infinity_war/01.%20The%20Avengers.mp3'),
    ('Travel Delays (Extended)', 2, 285, 'Alan Silvestri', 'https://www.ostmusic.org/sound/track/avengers_infinity_war/02.%20Travel%20Delays%20(Extended).mp3'),
    ('Undying Fidelity', 3, 305, 'Alan Silvestri', 'https://www.ostmusic.org/sound/track/avengers_infinity_war/03.%20Undying%20Fidelity.mp3'),
    ('No More Surprises', 4, 243, 'Alan Silvestri', 'https://www.ostmusic.org/sound/track/avengers_infinity_war/04.%20No%20More%20Surprises.mp3'),
    ('He Won''t Come Out (Extended)', 5, 217, 'Alan Silvestri', 'https://www.ostmusic.org/sound/track/avengers_infinity_war/05.%20He%20Won''t%20Come%20Out%20(Extended).mp3'),
    ('Field Trip', 6, 215, 'Alan Silvestri', 'https://www.ostmusic.org/sound/track/avengers_infinity_war/06.%20Field%20Trip.mp3')
) as t(title, num, secs, artist, url)
join media_objects mo on mo.object_key = t.url and mo.bucket = 'external';

-- ant-man-and-the-wasp: Человек-муравей и Оса (2018, Christophe Beck)
delete from tracks where soundtrack_id = 16;
insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)
select 16, t.title, t.num, t.secs, t.artist, mo.id
from (values
    ('It Ain''t Over Till the Wasp Lady Stings', 1, 154, 'Christophe Beck', 'http://www.ostmusic.org/sound/track/ant-man_and_the_wasp/01.%20It%20Ain''t%20Over%20Till%20the%20Wasp%20Lady%20Stings.mp3'),
    ('Prologue', 2, 221, 'Christophe Beck', 'http://www.ostmusic.org/sound/track/ant-man_and_the_wasp/02.%20Prologue.mp3'),
    ('Ghost in the Machine', 3, 74, 'Christophe Beck', 'http://www.ostmusic.org/sound/track/ant-man_and_the_wasp/03.%20Ghost%20in%20the%20Machine.mp3'),
    ('World''s Greatest Grandma', 4, 93, 'Christophe Beck', 'http://www.ostmusic.org/sound/track/ant-man_and_the_wasp/04.%20World''s%20Greatest%20Grandma.mp3'),
    ('A Little Nudge', 5, 228, 'Christophe Beck', 'http://www.ostmusic.org/sound/track/ant-man_and_the_wasp/05.%20A%20Little%20Nudge.mp3'),
    ('Feds', 6, 166, 'Christophe Beck', 'http://www.ostmusic.org/sound/track/ant-man_and_the_wasp/06.%20Feds.mp3')
) as t(title, num, secs, artist, url)
join media_objects mo on mo.object_key = t.url and mo.bucket = 'external';

-- captain-marvel: Капитан Марвел (2019, Pinar Toprak)
delete from tracks where soundtrack_id = 23;
insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)
select 23, t.title, t.num, t.secs, t.artist, mo.id
from (values
    ('Captain Marvel', 1, 135, 'Pinar Toprak', 'https://www.ostmusic.org/sound/track/captain_marvel/01.%20Captain%20Marvel.mp3'),
    ('Waking Up', 2, 88, 'Pinar Toprak', 'https://www.ostmusic.org/sound/track/captain_marvel/02.%20Waking%20Up.mp3'),
    ('Boarding the Train', 3, 90, 'Pinar Toprak', 'https://www.ostmusic.org/sound/track/captain_marvel/03.%20Boarding%20the%20Train.mp3'),
    ('Why Do You Fight?', 4, 74, 'Pinar Toprak', 'https://www.ostmusic.org/sound/track/captain_marvel/04.%20Why%20Do%20You%20Fight.mp3'),
    ('Let''s Bring Him Home', 5, 99, 'Pinar Toprak', 'https://www.ostmusic.org/sound/track/captain_marvel/05.%20Let-s%20Bring%20Him%20Home.mp3'),
    ('Entering Enemy Territory', 6, 214, 'Pinar Toprak', 'https://www.ostmusic.org/sound/track/captain_marvel/06.%20Entering%20Enemy%20Territory.mp3')
) as t(title, num, secs, artist, url)
join media_objects mo on mo.object_key = t.url and mo.bucket = 'external';

-- avengers-endgame: Мстители: Финал (2019, Alan Silvestri)
delete from tracks where soundtrack_id = 5;
insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)
select 5, t.title, t.num, t.secs, t.artist, mo.id
from (values
    ('Totally Fine', 1, 270, 'Alan Silvestri', 'https://www.ostmusic.org/sound/track/avengers_endgame/01.%20Alan%20Silvestri%20-%20Totally%20Fine.mp3'),
    ('Arrival', 2, 109, 'Alan Silvestri', 'https://www.ostmusic.org/sound/track/avengers_endgame/02.%20Alan%20Silvestri%20-%20Arrival.mp3'),
    ('No Trust', 3, 189, 'Alan Silvestri', 'https://www.ostmusic.org/sound/track/avengers_endgame/03.%20Alan%20Silvestri%20-%20No%20Trust.mp3'),
    ('Where Are They?', 4, 193, 'Alan Silvestri', 'https://www.ostmusic.org/sound/track/avengers_endgame/04.%20Alan%20Silvestri%20-%20Where%20Are%20They.mp3'),
    ('Becoming Whole Again', 5, 228, 'Alan Silvestri', 'https://www.ostmusic.org/sound/track/avengers_endgame/05.%20Alan%20Silvestri%20-%20Becoming%20Whole%20Again.mp3'),
    ('I Figured It Out', 6, 271, 'Alan Silvestri', 'https://www.ostmusic.org/sound/track/avengers_endgame/06.%20Alan%20Silvestri%20-%20I%20Figured%20It%20Out.mp3')
) as t(title, num, secs, artist, url)
join media_objects mo on mo.object_key = t.url and mo.bucket = 'external';

-- spider-man-far-from-home: Человек-паук: Вдали от дома (2019, Michael Giacchino)
delete from tracks where soundtrack_id = 18;
insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)
select 18, t.title, t.num, t.secs, t.artist, mo.id
from (values
    ('Far From Home Suite Home', 1, 508, 'Michael Giacchino', 'https://www.ostmusic.org/sound/track/spider_man_far_from_home/01.%20Far%20From%20Home%20Suite%20Home.mp3'),
    ('It''s Perfect', 2, 30, 'Michael Giacchino', 'https://www.ostmusic.org/sound/track/spider_man_far_from_home/02.%20It''s%20Perfect.mp3'),
    ('World''s Worst Water Feature', 3, 452, 'Michael Giacchino', 'https://www.ostmusic.org/sound/track/spider_man_far_from_home/03.%20World''s%20Worst%20Water%20Feature.mp3'),
    ('Multiple Realities', 4, 213, 'Michael Giacchino', 'https://www.ostmusic.org/sound/track/spider_man_far_from_home/04.%20Multiple%20Realities.mp3'),
    ('Brad to the Drone', 5, 213, 'Michael Giacchino', 'https://www.ostmusic.org/sound/track/spider_man_far_from_home/05.%20Brad%20to%20the%20Drone.mp3'),
    ('Change of Plans', 6, 149, 'Michael Giacchino', 'https://www.ostmusic.org/sound/track/spider_man_far_from_home/06.%20Change%20of%20Plans.mp3')
) as t(title, num, secs, artist, url)
join media_objects mo on mo.object_key = t.url and mo.bucket = 'external';

-- black-widow: Чёрная Вдова (2021, Lorne Balfe)
delete from tracks where soundtrack_id = 31;
insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)
select 31, t.title, t.num, t.secs, t.artist, mo.id
from (values
    ('Natasha''s Lullaby', 1, 204, 'Lorne Balfe', 'https://www.ostmusic.org/sound/track/black_widow/01.%20Natashas%20Lullaby.mp3'),
    ('Latrodectus', 2, 160, 'Lorne Balfe', 'https://www.ostmusic.org/sound/track/black_widow/02.%20Latrodectus.mp3'),
    ('Fireflies', 3, 193, 'Lorne Balfe', 'https://www.ostmusic.org/sound/track/black_widow/03.%20Fireflies.mp3'),
    ('The Pursuit', 4, 173, 'Lorne Balfe', 'https://www.ostmusic.org/sound/track/black_widow/04.%20The%20Pursuit.mp3'),
    ('The First Bite Is The Deepest', 5, 185, 'Lorne Balfe', 'https://www.ostmusic.org/sound/track/black_widow/05.%20The%20First%20Bite%20Is%20The%20Deepest.mp3'),
    ('Last Glimmer', 6, 260, 'Lorne Balfe', 'https://www.ostmusic.org/sound/track/black_widow/06.%20Last%20Glimmer.mp3')
) as t(title, num, secs, artist, url)
join media_objects mo on mo.object_key = t.url and mo.bucket = 'external';

-- shang-chi: Шан-Чи и легенда десяти колец (2021, Joel P. West)
delete from tracks where soundtrack_id = 32;
insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)
select 32, t.title, t.num, t.secs, t.artist, mo.id
from (values
    ('Xu Shang-Chi', 1, 176, 'Joel P. West', 'https://www.ostmusic.org/sound/track/shang-chi_and_the_legend_of_the_ten_rings/01.%20Xu%20Shang-Chi.mp3'),
    ('Your Father', 2, 194, 'Joel P. West', 'https://www.ostmusic.org/sound/track/shang-chi_and_the_legend_of_the_ten_rings/02.%20Your%20Father.mp3'),
    ('The Bamboo Spring', 3, 199, 'Joel P. West', 'https://www.ostmusic.org/sound/track/shang-chi_and_the_legend_of_the_ten_rings/03.%20The%20Bamboo%20Spring.mp3'),
    ('Your Mother', 4, 125, 'Joel P. West', 'https://www.ostmusic.org/sound/track/shang-chi_and_the_legend_of_the_ten_rings/04.%20Your%20Mother.mp3'),
    ('Training', 5, 115, 'Joel P. West', 'https://www.ostmusic.org/sound/track/shang-chi_and_the_legend_of_the_ten_rings/05.%20Training.mp3'),
    ('Brother And Sister', 6, 98, 'Joel P. West', 'https://www.ostmusic.org/sound/track/shang-chi_and_the_legend_of_the_ten_rings/06.%20Brother%20and%20Sister.mp3')
) as t(title, num, secs, artist, url)
join media_objects mo on mo.object_key = t.url and mo.bucket = 'external';

-- eternals: Вечные (2021, Ramin Djawadi)
delete from tracks where soundtrack_id = 24;
insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)
select 24, t.title, t.num, t.secs, t.artist, mo.id
from (values
    ('Eternals Theme', 1, 227, 'Ramin Djawadi', 'https://www.ostmusic.org/sound/track/eternals/01.%20Eternals%20Theme.mp3'),
    ('It Is Time', 2, 137, 'Ramin Djawadi', 'https://www.ostmusic.org/sound/track/eternals/02.%20It%20Is%20Time.mp3'),
    ('Mission', 3, 270, 'Ramin Djawadi', 'https://www.ostmusic.org/sound/track/eternals/03.%20Mission.mp3'),
    ('Somewhere in Time', 4, 99, 'Ramin Djawadi', 'https://www.ostmusic.org/sound/track/eternals/04.%20Somewhere%20in%20Time.mp3'),
    ('The Domo', 5, 117, 'Ramin Djawadi', 'https://www.ostmusic.org/sound/track/eternals/05.%20The%20Domo.mp3'),
    ('Joie De Vivre', 6, 133, 'Ramin Djawadi', 'https://www.ostmusic.org/sound/track/eternals/06.%20Joie%20De%20Vivre.mp3')
) as t(title, num, secs, artist, url)
join media_objects mo on mo.object_key = t.url and mo.bucket = 'external';

-- spider-man-no-way-home: Человек-паук: Нет пути домой (2021, Michael Giacchino)
delete from tracks where soundtrack_id = 28;
insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)
select 28, t.title, t.num, t.secs, t.artist, mo.id
from (values
    ('Titles', 1, 71, 'Michael Giacchino', 'https://www.ostmusic.org/sound/track/spider_man_no_way_home/01.%20Titles.mp3'),
    ('Opening Scene', 2, 52, 'Michael Giacchino', 'https://www.ostmusic.org/sound/track/spider_man_no_way_home/02.%20Opening%20Scene.mp3'),
    ('Peter Parker is Spider-Man!', 3, 137, 'Michael Giacchino', 'https://www.ostmusic.org/sound/track/spider_man_no_way_home/03.%20Peter%20Parker%20is%20Spider-Man.mp3'),
    ('Downbeat - Price of Fame', 4, 65, 'Michael Giacchino', 'https://www.ostmusic.org/sound/track/spider_man_no_way_home/04.%20Downbeat.%20Price%20of%20Fame.mp3'),
    ('Go To The Wizard?', 5, 113, 'Michael Giacchino', 'https://www.ostmusic.org/sound/track/spider_man_no_way_home/05.%20Go%20To%20The%20Wizard.mp3'),
    ('Casting the Spell', 6, 206, 'Michael Giacchino', 'https://www.ostmusic.org/sound/track/spider_man_no_way_home/06.%20Casting%20the%20Spell.mp3')
) as t(title, num, secs, artist, url)
join media_objects mo on mo.object_key = t.url and mo.bucket = 'external';

-- doctor-strange-multiverse-of-madness: Доктор Стрэндж: В мультивселенной безумия (2022, Danny Elfman)
delete from tracks where soundtrack_id = 33;
insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)
select 33, t.title, t.num, t.secs, t.artist, mo.id
from (values
    ('Multiverse of Madness', 1, 157, 'Danny Elfman', 'https://www.ostmusic.org/sound/track/doctor_strange_in_the_multiverse_of_madness/01.%20Multiverse%20of%20Madness.mp3'),
    ('On the Run', 2, 137, 'Danny Elfman', 'https://www.ostmusic.org/sound/track/doctor_strange_in_the_multiverse_of_madness/02.%20On%20the%20Run.mp3'),
    ('Strange Awakens', 3, 42, 'Danny Elfman', 'https://www.ostmusic.org/sound/track/doctor_strange_in_the_multiverse_of_madness/03.%20Strange%20Awakens.mp3'),
    ('The Apple Orchard', 4, 198, 'Danny Elfman', 'https://www.ostmusic.org/sound/track/doctor_strange_in_the_multiverse_of_madness/04.%20The%20Apple%20Orchard.mp3'),
    ('Are You Happy', 5, 68, 'Danny Elfman', 'https://www.ostmusic.org/sound/track/doctor_strange_in_the_multiverse_of_madness/05.%20Are%20You%20Happy.mp3'),
    ('Gargantos', 6, 170, 'Danny Elfman', 'https://www.ostmusic.org/sound/track/doctor_strange_in_the_multiverse_of_madness/06.%20Gargantos.mp3')
) as t(title, num, secs, artist, url)
join media_objects mo on mo.object_key = t.url and mo.bucket = 'external';

-- thor-love-and-thunder: Тор: Любовь и гром (2022, Michael Giacchino)
delete from tracks where soundtrack_id = 27;
insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)
select 27, t.title, t.num, t.secs, t.artist, mo.id
from (values
    ('Mama''s Got a Brand New Hammer', 1, 371, 'Michael Giacchino', 'https://www.ostmusic.org/sound/track/thor_love_and_thunder/01.%20Mamas%20Got%20a%20Brand%20New%20Hammer.mp3'),
    ('Just Desert', 2, 145, 'Michael Giacchino', 'https://www.ostmusic.org/sound/track/thor_love_and_thunder/02.%20Just%20Desert.mp3'),
    ('Indigarr with the Diva', 3, 104, 'Michael Giacchino', 'https://www.ostmusic.org/sound/track/thor_love_and_thunder/03.%20Indigarr%20with%20the%20Diva.mp3'),
    ('The Not Ready for New Asgard Players', 4, 99, 'Michael Giacchino', 'https://www.ostmusic.org/sound/track/thor_love_and_thunder/04.%20The%20Not%20Ready%20for%20New%20Asgard%20Players.mp3'),
    ('See Jane Thor', 5, 69, 'Michael Giacchino', 'https://www.ostmusic.org/sound/track/thor_love_and_thunder/05.%20See%20Jane%20Thor.mp3'),
    ('Distressed Out', 6, 159, 'Michael Giacchino', 'https://www.ostmusic.org/sound/track/thor_love_and_thunder/06.%20Distressed%20Out.mp3')
) as t(title, num, secs, artist, url)
join media_objects mo on mo.object_key = t.url and mo.bucket = 'external';

-- black-panther-wakanda-forever: Чёрная Пантера: Ваканда навеки (2022, VA)
delete from tracks where soundtrack_id = 29;
insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)
select 29, t.title, t.num, t.secs, t.artist, mo.id
from (values
    ('Lift Me Up', 1, 197, 'VA', 'https://www.ostmusic.org/sound/track/black_panther_wakanda_forever/01.%20Lift%20Me%20Up.mp3'),
    ('Love & Loyalty (Believe)', 2, 381, 'VA', 'https://www.ostmusic.org/sound/track/black_panther_wakanda_forever/02.%20Love%20Loyalty%20(Believe).mp3'),
    ('Alone', 3, 222, 'VA', 'https://www.ostmusic.org/sound/track/black_panther_wakanda_forever/03.%20Alone.mp3'),
    ('No Woman No Cry', 4, 213, 'VA', 'https://www.ostmusic.org/sound/track/black_panther_wakanda_forever/04.%20No%20Woman%20No%20Cry.mp3'),
    ('Árboles Bajo El Mar', 5, 262, 'VA', 'https://www.ostmusic.org/sound/track/black_panther_wakanda_forever/05.%20Arboles%20Bajo%20El%20Mar.mp3'),
    ('Con La Brisa', 6, 167, 'VA', 'https://www.ostmusic.org/sound/track/black_panther_wakanda_forever/06.%20Con%20La%20Brisa.mp3')
) as t(title, num, secs, artist, url)
join media_objects mo on mo.object_key = t.url and mo.bucket = 'external';

-- ant-man-and-the-wasp-quantumania: Человек-муравей и Оса: Квантомания (2023, Christophe Beck)
delete from tracks where soundtrack_id = 25;
insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)
select 25, t.title, t.num, t.secs, t.artist, mo.id
from (values
    ('Theme from ''Quantumania''', 1, 153, 'Christophe Beck', 'https://www.ostmusic.org/sound/track/ant-man_and_the_wasp_quantumania/01.%20Theme%20from%20Quantumania.mp3'),
    ('We Should Be Dead', 2, 141, 'Christophe Beck', 'https://www.ostmusic.org/sound/track/ant-man_and_the_wasp_quantumania/02.%20We%20Should%20Be%20Dead.mp3'),
    ('What Is This Place?', 3, 108, 'Christophe Beck', 'https://www.ostmusic.org/sound/track/ant-man_and_the_wasp_quantumania/03.%20What%20Is%20This%20Place.mp3'),
    ('Skies of Axia', 4, 164, 'Christophe Beck', 'https://www.ostmusic.org/sound/track/ant-man_and_the_wasp_quantumania/04.%20Skies%20of%20Axia.mp3'),
    ('The Hunter', 5, 264, 'Christophe Beck', 'https://www.ostmusic.org/sound/track/ant-man_and_the_wasp_quantumania/05.%20The%20Hunter.mp3'),
    ('Fifty Shades of Kang', 6, 203, 'Christophe Beck', 'https://www.ostmusic.org/sound/track/ant-man_and_the_wasp_quantumania/06.%20Fifty%20Shades%20of%20Kang.mp3')
) as t(title, num, secs, artist, url)
join media_objects mo on mo.object_key = t.url and mo.bucket = 'external';

-- guardians-of-the-galaxy-vol-3: Стражи Галактики. Часть 3 (2023, VA)
delete from tracks where soundtrack_id = 34;
insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)
select 34, t.title, t.num, t.secs, t.artist, mo.id
from (values
    ('Creep (Acoustic)', 1, 259, 'VA', 'https://www.ostmusic.org/sound/track/guardians_of_the_galaxy_volume_3/01.%20Radiohead%20-%20Creep%20(Acoustic).mp3'),
    ('Crazy On You', 2, 294, 'VA', 'https://www.ostmusic.org/sound/track/guardians_of_the_galaxy_volume_3/02.%20Heart%20-%20Crazy%20On%20You.mp3'),
    ('Since You Been Gone', 3, 197, 'VA', 'https://www.ostmusic.org/sound/track/guardians_of_the_galaxy_volume_3/03.%20Rainbow%20-%20Since%20You%20Been%20Gone.mp3'),
    ('In the Meantime', 4, 300, 'VA', 'https://www.ostmusic.org/sound/track/guardians_of_the_galaxy_volume_3/04.%20Spacehog%20-%20In%20the%20Meantime.mp3'),
    ('Reasons', 5, 300, 'VA', 'https://www.ostmusic.org/sound/track/guardians_of_the_galaxy_volume_3/05.%20Earth%20Wind%20Fire%20-%20Reasons.mp3'),
    ('Do You Realize??', 6, 213, 'VA', 'https://www.ostmusic.org/sound/track/guardians_of_the_galaxy_volume_3/06.%20The%20Flaming%20Lips%20-%20Do%20You%20Realize.mp3')
) as t(title, num, secs, artist, url)
join media_objects mo on mo.object_key = t.url and mo.bucket = 'external';

-- deadpool-and-wolverine: Дэдпул и Росомаха (2024, Rob Simonsen)
delete from tracks where soundtrack_id = 30;
insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)
select 30, t.title, t.num, t.secs, t.artist, mo.id
from (values
    ('Only You (Re-Recorded)', 1, 165, 'Rob Simonsen', 'https://www.ostmusic.org/sound/track/deadpool_and_wolverine/01.%20Only%20You%20(Re-Recorded).mp3'),
    ('Bye Bye Bye', 2, 200, 'Rob Simonsen', 'https://www.ostmusic.org/sound/track/deadpool_and_wolverine/02.%20Bye%20Bye%20Bye.mp3'),
    ('Angel Of The Morning', 3, 193, 'Rob Simonsen', 'https://www.ostmusic.org/sound/track/deadpool_and_wolverine/03.%20Angel%20Of%20The%20Morning.mp3'),
    ('SLASH', 4, 192, 'Rob Simonsen', 'https://www.ostmusic.org/sound/track/deadpool_and_wolverine/04.%20SLASH.mp3'),
    ('Glamorous', 5, 178, 'Rob Simonsen', 'https://www.ostmusic.org/sound/track/deadpool_and_wolverine/05.%20Glamorous.mp3'),
    ('Iris', 6, 290, 'Rob Simonsen', 'https://www.ostmusic.org/sound/track/deadpool_and_wolverine/06.%20Iris.mp3')
) as t(title, num, secs, artist, url)
join media_objects mo on mo.object_key = t.url and mo.bucket = 'external';

-- captain-america-brave-new-world: Капитан Америка: Новый мир (2025, Laura Karpman)
delete from tracks where soundtrack_id = 35;
insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)
select 35, t.title, t.num, t.secs, t.artist, mo.id
from (values
    ('Captain America: Brave New World Main Title', 1, 224, 'Laura Karpman', 'https://www.ostmusic.org/sound/track/captain_america_brave_new_world/01.%20Captain%20America%20Brave%20New%20World%20Main%20Title.mp3'),
    ('Brave New World', 2, 170, 'Laura Karpman', 'https://www.ostmusic.org/sound/track/captain_america_brave_new_world/02.%20Brave%20New%20World.mp3'),
    ('President Ross', 3, 106, 'Laura Karpman', 'https://www.ostmusic.org/sound/track/captain_america_brave_new_world/03.%20President%20Ross.mp3'),
    ('Courtyard', 4, 42, 'Laura Karpman', 'https://www.ostmusic.org/sound/track/captain_america_brave_new_world/04.%20Courtyard.mp3'),
    ('Hostages Saved', 5, 138, 'Laura Karpman', 'https://www.ostmusic.org/sound/track/captain_america_brave_new_world/05.%20Hostages%20Saved.mp3'),
    ('Aftermath', 6, 155, 'Laura Karpman', 'https://www.ostmusic.org/sound/track/captain_america_brave_new_world/06.%20Aftermath.mp3')
) as t(title, num, secs, artist, url)
join media_objects mo on mo.object_key = t.url and mo.bucket = 'external';

-- thunderbolts: Громовержцы* (2025, Son Lux)
delete from tracks where soundtrack_id = 37;
insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)
select 37, t.title, t.num, t.secs, t.artist, mo.id
from (values
    ('There''s Something Wrong With Me', 1, 92, 'Son Lux', 'https://www.ostmusic.org/sound/track/thunderbolts/01.%20Theres%20Something%20Wrong%20With%20Me.mp3'),
    ('I Needed That Face', 2, 43, 'Son Lux', 'https://www.ostmusic.org/sound/track/thunderbolts/02.%20I%20Needed%20That%20Face.mp3'),
    ('The Light Inside You Is Dim', 3, 83, 'Son Lux', 'https://www.ostmusic.org/sound/track/thunderbolts/03.%20The%20Light%20Inside%20You%20Is%20Dim.mp3'),
    ('Last Assignment', 4, 106, 'Son Lux', 'https://www.ostmusic.org/sound/track/thunderbolts/04.%20Last%20Assignment.mp3'),
    ('I''m Not Here For You', 5, 161, 'Son Lux', 'https://www.ostmusic.org/sound/track/thunderbolts/05.%20Im%20Not%20Here%20For%20You.mp3'),
    ('Countdown', 6, 143, 'Son Lux', 'https://www.ostmusic.org/sound/track/thunderbolts/06.%20Countdown.mp3')
) as t(title, num, secs, artist, url)
join media_objects mo on mo.object_key = t.url and mo.bucket = 'external';

-- fantastic-four-first-steps: Фантастическая четвёрка: Первые шаги (2025, Michael Giacchino)
delete from tracks where soundtrack_id = 26;
insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)
select 26, t.title, t.num, t.secs, t.artist, mo.id
from (values
    ('The Fantastic Four: First Steps Main Theme Extended Version', 1, 250, 'Michael Giacchino', 'https://www.ostmusic.org/sound/track/the_fantastic_four_first_steps/01.%20The%20Fantastic%20Four%20First%20Steps%20Main%20Theme%20Extended%20Version.mp3'),
    ('Pregnancy Testing 1, 2, 3', 2, 118, 'Michael Giacchino', 'https://www.ostmusic.org/sound/track/the_fantastic_four_first_steps/02.%20Pregnancy%20Testing%201,%202,%203.mp3'),
    ('Fantastic Four, First Cue', 3, 334, 'Michael Giacchino', 'https://www.ostmusic.org/sound/track/the_fantastic_four_first_steps/03.%20Fantastic%20Four,%20First%20Cue.mp3'),
    ('Herald Today, Gone Tomorrow', 4, 228, 'Michael Giacchino', 'https://www.ostmusic.org/sound/track/the_fantastic_four_first_steps/04.%20Herald%20Today,%20Gone%20Tomorrow.mp3'),
    ('Out to Launch', 5, 371, 'Michael Giacchino', 'https://www.ostmusic.org/sound/track/the_fantastic_four_first_steps/05.%20Out%20to%20Launch.mp3'),
    ('A Galactus Case of the Munchies', 6, 188, 'Michael Giacchino', 'https://www.ostmusic.org/sound/track/the_fantastic_four_first_steps/06.%20A%20Galactus%20Case%20of%20the%20Munchies.mp3')
) as t(title, num, secs, artist, url)
join media_objects mo on mo.object_key = t.url and mo.bucket = 'external';

-- spider-man-brand-new-day: Человек-паук: Новый день (2026, Michael Giacchino)
delete from tracks where soundtrack_id = 38;
insert into tracks (soundtrack_id, title, track_number, duration_seconds, artist_name, audio_media_id)
select 38, t.title, t.num, t.secs, t.artist, mo.id
from (values
    ('Web Letter Days', 1, 159, 'Michael Giacchino', 'https://www.ostmusic.org/sound/track/spider_man_brand_new_day/01.%20Web%20Letter%20Days.mp3'),
    ('A Good Day to Dive', 2, 250, 'Michael Giacchino', 'https://www.ostmusic.org/sound/track/spider_man_brand_new_day/02.%20A%20Good%20Day%20to%20Dive.mp3'),
    ('Possession is Nine-Tenths of the Brawl', 3, 228, 'Michael Giacchino', 'https://www.ostmusic.org/sound/track/spider_man_brand_new_day/03.%20Possession%20is%20Nine-Tenths%20of%20the%20Brawl.mp3'),
    ('What''s Your Damage Control', 4, 39, 'Michael Giacchino', 'https://www.ostmusic.org/sound/track/spider_man_brand_new_day/04.%20Whats%20Your%20Damage%20Control.mp3'),
    ('The Metzger Set', 5, 97, 'Michael Giacchino', 'https://www.ostmusic.org/sound/track/spider_man_brand_new_day/05.%20The%20Metzger%20Set.mp3'),
    ('Ned Man Walking', 6, 69, 'Michael Giacchino', 'https://www.ostmusic.org/sound/track/spider_man_brand_new_day/06.%20Ned%20Man%20Walking.mp3')
) as t(title, num, secs, artist, url)
join media_objects mo on mo.object_key = t.url and mo.bucket = 'external';

delete from media_objects mo
where not exists (select 1 from movie_images x where x.media_object_id = mo.id)
  and not exists (select 1 from character_images x where x.media_object_id = mo.id)
  and not exists (select 1 from person_images x where x.media_object_id = mo.id)
  and not exists (select 1 from soundtracks x where x.cover_media_id = mo.id)
  and not exists (select 1 from tracks x where x.audio_media_id = mo.id);
