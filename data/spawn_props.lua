---Entity files of the game which the spawn menu lists as props: what stands in the world (decoration, devices,
---containers of loot, things people hold), by the folders they are in. These are the names of the files and nothing
---of what is in them.
---The list was made from the lists of files of the archives of the game of the build 3.0.88.46235, Phantom Liberty
---included ('ep1' folders): every '.ent' file of 'environment', 'gameplay\devices', 'gameplay\loot',
---'gameplay\items', 'items\interactive', 'items\light_crowd_items', 'prefabs' and 'static', but for the files
---the developers have tried things on ('test' in the name). A game without Phantom Liberty makes nothing
---of the files of 'ep1'.
---It is built by data/build_spawn_props.py, and is not to be changed by hand.

---@class SpawnPropFolder
---@field [1] string The folder
---@field [2] string[] The files of it, with no '.ent'

---@type SpawnPropFolder[]
return {
    { [[base\environment\architecture\_dynamic\fence]], {
        "wk_01_rigid_fence_a"
    } },
    { [[base\environment\architecture\_dynamic\meat_factory_garage_catwalk]], {
        "meat_factory_garage_catwalk_barrier_phx_a", "meat_factory_garage_catwalk_barrier_phx_b",
        "meat_factory_garage_catwalk_phx_a"
    } },
    { [[base\environment\architecture\_temp\generic_elevator]], {
        "car_elevator", "cargo_av_flying", "cargo_ship_swimming", "cc_elevator_v1", "cc_elevator_v2",
        "militech_elevator"
    } },
    { [[base\environment\architecture\city_center\arasaka_tower\exterior]], {
        "ext_arasaka_tower_bottom_window_c_h400_w300_dst"
    } },
    { [[base\environment\architecture\city_center\arasaka_tower\interior\lobby\destruction]], {
        "int_arasaka_tower_lobby_a_ceo_railing_a_end_b_dst", "int_arasaka_tower_lobby_a_ceo_railing_a_end_b_short_dst",
        "int_arasaka_tower_lobby_a_ceo_railing_a_end_b_short_pole_dst",
        "int_arasaka_tower_lobby_a_ceo_railing_a_stairs_nm_h200_bottom_dst",
        "int_arasaka_tower_lobby_a_ceo_railing_a_stairs_nm_h200_top_dst",
        "int_arasaka_tower_lobby_a_ceo_railing_a_stairs_slope_a_dst",
        "int_arasaka_tower_lobby_a_ceo_railing_a_stairs_slope_b_dst", "int_arasaka_tower_lobby_a_ceo_railing_l800_dst",
        "int_arasaka_tower_lobby_a_reception_a_deco_a_h800_dst_4_sided_ent"
    } },
    { [[base\environment\architecture\city_center\arasaka_tower\interior\lobby]], {
        "int_arasaka_tower_lobby_ceo_cover_a_dst"
    } },
    { [[base\environment\architecture\common\int\int_ent_apartment_a\_dst]], {
        "int_ent_apartment_a_pillar_w80_l100_a_dst_ent"
    } },
    { [[base\environment\architecture\common\int\int_ent_industrial_a]], {
        "int_ent_industrial_a_skylight_ceiling_l100_w100_a_glass_dst",
        "int_ent_industrial_a_skylight_ceiling_l100_w300_a_glass_dst",
        "int_ent_industrial_a_skylight_ceiling_l200_w300_a_glass_dst",
        "int_ent_industrial_a_skylight_ceiling_l300_w300_a_glass_dst"
    } },
    { [[base\environment\architecture\common\int\int_mlt_jp_arasaka_a]], {
        "arasaka_logo_tree", "int_mlt_jp_arasaka_a_railing_a_bottom_w40_l300_glass_a_glass_l150_end_dst",
        "int_mlt_jp_arasaka_a_railing_a_bottom_w40_l300_glass_a_glass_l150_mid_dst",
        "int_mlt_jp_arasaka_a_railing_a_bottom_w40_l300_glass_a_glass_l300_mid_dst",
        "int_mlt_jp_arasaka_a_wall_a_office_window_a_w100_c90_glass_dst",
        "int_mlt_jp_arasaka_a_wall_a_office_window_a_w100_glass_dst",
        "int_mlt_jp_arasaka_a_wall_a_office_window_a_w150_end_glass_dst",
        "int_mlt_jp_arasaka_a_wall_a_office_window_a_w300_glass_dst"
    } },
    { [[base\environment\architecture\common\int\int_mlt_office_a\_destructible\int_mlt_office_floor_a_l300_w1200_dst]], {
        "int_mlt_office_floor_a_l300_w1200_dst"
    } },
    { [[base\environment\architecture\common\int\int_mlt_office_a\_destructible\int_mlt_office_floor_a_l600_dst]], {
        "int_mlt_office_floor_a_l600_dst_a"
    } },
    { [[base\environment\architecture\common\int\int_mlt_orbital_station_a]], {
        "int_mlt_orbital_station_a_cubicle_wall_glass_dst", "int_mlt_orbital_station_a_wall_angle_shelf_glass_dst"
    } },
    { [[base\environment\architecture\common\int\int_nkt_jp_apartment_a]], {
        "int_nkt_jp_apartment_a_deco_zigzag_a_h400_l75_dst", "int_nkt_jp_apartment_a_deco_zigzag_b_h400_l75_dst",
        "int_nkt_jp_apartment_a_handrail_l100_b_black_tint_dst", "int_nkt_jp_apartment_a_handrail_l100_b_deafult_dst",
        "int_nkt_jp_apartment_a_handrail_l100_b_plastic_red_dst",
        "int_nkt_jp_apartment_a_handrail_l100_c_black_tint_dst", "int_nkt_jp_apartment_a_handrail_l100_c_dst",
        "int_nkt_jp_apartment_a_handrail_l100_c_plastic_red_dst",
        "int_nkt_jp_apartment_a_handrail_l100_d_black_tint_dst", "int_nkt_jp_apartment_a_handrail_l100_d_dst",
        "int_nkt_jp_apartment_a_handrail_l100_d_plastic_red_dst",
        "int_nkt_jp_apartment_a_handrail_l200_b_black_tint_dst", "int_nkt_jp_apartment_a_handrail_l200_b_dst",
        "int_nkt_jp_apartment_a_handrail_l200_b_plastic_red_dst",
        "int_nkt_jp_apartment_a_handrail_l200_b_slope_l_black_tint_dst",
        "int_nkt_jp_apartment_a_handrail_l200_b_slope_l_dst",
        "int_nkt_jp_apartment_a_handrail_l200_b_slope_l_plastic_red_dst",
        "int_nkt_jp_apartment_a_handrail_l200_b_slope_r_black_tint_dst",
        "int_nkt_jp_apartment_a_handrail_l200_b_slope_r_dst",
        "int_nkt_jp_apartment_a_handrail_l200_b_slope_r_plastic_red_dst",
        "int_nkt_jp_apartment_a_handrail_l20_b_black_tint_dst", "int_nkt_jp_apartment_a_handrail_l20_b_dst",
        "int_nkt_jp_apartment_a_handrail_l20_b_plastic_red_dst",
        "int_nkt_jp_apartment_a_handrail_l300_b_black_tint_dst", "int_nkt_jp_apartment_a_handrail_l300_b_dst",
        "int_nkt_jp_apartment_a_handrail_l300_b_plastic_red_dst",
        "int_nkt_jp_apartment_a_handrail_l300_b_slope_l_black_tint_dst",
        "int_nkt_jp_apartment_a_handrail_l300_b_slope_l_dst",
        "int_nkt_jp_apartment_a_handrail_l300_b_slope_l_plastic_red_dst",
        "int_nkt_jp_apartment_a_handrail_l300_b_slope_r_black_tint_dst",
        "int_nkt_jp_apartment_a_handrail_l300_b_slope_r_dst",
        "int_nkt_jp_apartment_a_handrail_l300_b_slope_r_plastic_red_dst",
        "int_nkt_jp_apartment_a_handrail_l30_b_black_tint_dst", "int_nkt_jp_apartment_a_handrail_l30_b_dst",
        "int_nkt_jp_apartment_a_handrail_l30_b_plastic_red_dst", "int_nkt_jp_apartment_a_handrail_l60_b_black_tint_dst",
        "int_nkt_jp_apartment_a_handrail_l60_b_dst", "int_nkt_jp_apartment_a_handrail_l60_b_plastic_red_dst",
        "int_nkt_jp_apartment_a_handrail_l80_b_black_tint_dst", "int_nkt_jp_apartment_a_handrail_l80_b_dst",
        "int_nkt_jp_apartment_a_handrail_l80_b_plastic_red_dst", "int_nkt_jp_apartment_a_handrail_l80_c_black_tint_dst",
        "int_nkt_jp_apartment_a_handrail_l80_c_dst", "int_nkt_jp_apartment_a_handrail_l80_c_plastic_red_dst",
        "int_nkt_jp_apartment_a_handrail_l80_d_black_tint_dst", "int_nkt_jp_apartment_a_handrail_l80_d_dst",
        "int_nkt_jp_apartment_a_handrail_l80_d_plastic_red_dst", "int_nkt_jp_apartment_a_wall_f_h800_l90_a_dst",
        "int_nkt_jp_apartment_a_wall_g_h800_l90_a_dst", "int_nkt_jp_apartment_a_wall_g_l400_a_end_a_dst",
        "int_nkt_jp_apartment_a_wall_g_l600_a_end_a_dst", "int_nkt_jp_apartment_a_wall_g_l90_a_dst",
        "int_nkt_jp_apartment_a_wall_glass_l100_a_dst", "int_nkt_jp_apartment_a_wall_glass_l200_a_dst",
        "int_nkt_jp_apartment_a_wall_glass_l300_a_dst", "int_nkt_jp_apartment_a_wall_glass_l600_a_dst",
        "int_nkt_jp_apartment_a_wall_glass_l900_a_dst", "int_nkt_jp_apartment_a_wall_h_h200_l90_a_dst",
        "int_nkt_jp_apartment_a_wall_h_h800_l90_a_dst", "int_nkt_jp_apartment_a_wall_k_h100_l100_a_dst",
        "int_nkt_jp_apartment_a_wall_window_door_double_back_h400_l300_b_glass_dst"
    } },
    { [[base\environment\architecture\common\megabuilding\megabuilding_interior\apartments\vs_apartment]], {
        "int_mlt_orbital_station_a_wall_shower_glass_dst"
    } },
    { [[base\environment\architecture\common\windows\window_generic]], {
        "window_generic_tall_w100_a_dark_dst", "window_generic_tall_w100_a_dst", "window_generic_tall_w200_a_dark_dst",
        "window_generic_tall_w200_a_dst", "window_generic_tall_w75_a_dark_dst", "window_generic_tall_w75_a_dst",
        "window_generic_w100_a_glass_dst", "window_generic_w100_a_glass_frosted_dst",
        "window_generic_w100_a_glass_yellow_dst", "window_generic_w100_b_glass_dst",
        "window_generic_w100_b_glass_frosted_dst", "window_generic_w100_b_glass_yellow_dst",
        "window_generic_w150_a_glass_dst", "window_generic_w150_a_glass_frosted_dst",
        "window_generic_w150_a_glass_yellow_dst", "window_generic_w250_a_glass_dst",
        "window_generic_w250_a_glass_frosted_dst", "window_generic_w250_a_glass_yellow_dst",
        "window_generic_w50_a_glass_dst", "window_generic_w50_a_glass_frosted_dst",
        "window_generic_w50_a_glass_yellow_dst", "window_generic_w50_b_glass_dst",
        "window_generic_w50_b_glass_frosted_dst", "window_generic_w50_b_glass_yellow_dst",
        "window_generic_w75_a_glass_dst", "window_generic_w75_a_glass_frosted_dst",
        "window_generic_w75_a_glass_yellow_dst", "window_generic_w75_b_glass_dst",
        "window_generic_w75_b_glass_frosted_dst", "window_generic_w75_b_glass_yellow_dst"
    } },
    { [[base\environment\architecture\heywood\vista_del_rey]], {
        "atlas_statue_vdr"
    } },
    { [[base\environment\architecture\megabuilding\decorations\bench\_dst]], {
        "megabuilding_deco_bench_aa_dst_ent", "megabuilding_deco_bench_ab_dst_ent",
        "megabuilding_deco_bench_ac_dst_ent", "megabuilding_deco_bench_ad_dst_ent"
    } },
    { [[base\environment\architecture\north_harbor\meat_factory\garage\_dst\maelstrom_factory_garage_structural_pillar_w150_l150_a_dst]], {
        "mael_factor_garage_struct_pill_w150_l150_a_v1_dst_ent",
        "maelstrom_factory_garage_structural_pillar_w150_l150_a_v2_dst_ent",
        "maelstrom_factory_garage_structural_pillar_w150_l150_a_v3_dst_ent",
        "maelstrom_factory_garge_structural_pillar_w150_l150_a_v4_dst_ent"
    } },
    { [[base\environment\architecture\pacifica\coast_view\mall\_destruction\advertising_lifted_a_horizontal_dst]], {
        "advertising_lifted_a_horizontal_frame"
    } },
    { [[base\environment\architecture\pacifica\coast_view\mall\_destruction\advertising_lifted_a_vertical_dst]], {
        "advertising_lifted_a_vertical_dst"
    } },
    { [[base\environment\architecture\pacifica\coast_view\mall\_destruction\advertising_lifted_a_vertical_small_dst]], {
        "advertising_lifted_a_vertical_small_dst", "advertising_lifted_a_vertical_small_screen_dst"
    } },
    { [[base\environment\architecture\pacifica\coast_view\mall\_destruction\int_ent_mall_column_capital_w100_a]], {
        "int_ent_mall_column_capital_w100_a_dst", "int_ent_mall_column_capital_w100_a_dst_lvl_-6"
    } },
    { [[base\environment\architecture\pacifica\coast_view\mall\_destruction\int_ent_mall_column_low_w330_a]], {
        "int_ent_mall_column_low_w330_a"
    } },
    { [[base\environment\architecture\pacifica\coast_view\mall\_destruction\int_ent_mall_floor_l100_w100_dst_a]], {
        "int_ent_mall_floor_l100_w100_dst_a"
    } },
    { [[base\environment\architecture\pacifica\coast_view\mall\_destruction\int_ent_mall_floor_l100_w100_dst_b]], {
        "int_ent_mall_floor_l100_w100_dst_b"
    } },
    { [[base\environment\architecture\pacifica\coast_view\mall\_destruction\int_ent_mall_floor_l300_w100_dst_a]], {
        "int_ent_mall_floor_l300_w100_dst_a"
    } },
    { [[base\environment\architecture\pacifica\coast_view\mall\_destruction\int_ent_mall_floor_l300_w100_dst_b]], {
        "int_ent_mall_floor_l300_w100_dst_b"
    } },
    { [[base\environment\architecture\pacifica\coast_view\mall\_destruction\int_ent_mall_handrail_w400_a_glass_a]], {
        "int_ent_mall_handrail_w400_a_glass_a"
    } },
    { [[base\environment\architecture\pacifica\coast_view\mall\_destruction\int_ent_mall_pillar_base_a]], {
        "int_ent_mall_pillar_base_a_dst", "int_ent_mall_pillar_base_a_dst_lvl_4",
        "int_ent_mall_pillar_base_a_dst_lvl_5", "int_ent_mall_pillar_base_a_dst_lvl_6",
        "int_ent_mall_pillar_base_a_dst_lvl_7"
    } },
    { [[base\environment\architecture\pacifica\coast_view\mall\_destruction\int_ent_mall_pillar_w100_a_01]], {
        "int_ent_mall_pillar_w100_a_01_dst", "int_ent_mall_pillar_w100_a_01_dst_lvl_01",
        "int_ent_mall_pillar_w100_a_01_dst_lvl_02", "int_ent_mall_pillar_w100_a_01_dst_lvl_03",
        "int_ent_mall_pillar_w100_a_01_dst_lvl_04", "int_ent_mall_pillar_w100_a_01_dst_lvl_05",
        "int_ent_mall_pillar_w100_a_01_dst_lvl_06"
    } },
    { [[base\environment\architecture\watson\japan_town\building\scavengers\apartments\apartment_surgery]], {
        "scavengers_apartment_beam", "scavengers_apartment_wall", "scavengers_surgery_apartment_wall_b_dst"
    } },
    { [[base\environment\architecture\watson\kabuki\destructible]], {
        "wat_kab_shack_a_v1_lamp_light_dst", "wat_kab_shack_a_v3_lamp_dst"
    } },
    { [[base\environment\architecture\watson\kabuki]], {
        "wat_kab_shack_a_wall_window_l300_aa_glass_dst", "wat_kab_shack_a_wall_window_l300_ab_glass_dst",
        "wat_kab_shack_a_wall_window_l300_ac_glass_dst"
    } },
    { [[base\environment\architecture\watson\north_harbor\meat_factory\_destruction\meat_factory_pillar]], {
        "meat_factory_pillar_a_dst_3_sided_ent", "meat_factory_pillar_a_dst_4_sided_ent"
    } },
    { [[base\environment\architecture\westbrook\charter_hill]], {
        "wbr_cha_building_a_wall_handrail_w100_h110_a_broken_glass_dst",
        "wbr_cha_building_a_wall_handrail_w100_h110_aa_glass_dst",
        "wbr_cha_building_a_wall_handrail_w150_h110_a_broken_glass_dst",
        "wbr_cha_building_a_wall_handrail_w150_h110_aa_glass_dst",
        "wbr_cha_building_a_wall_handrail_w300_h110_a_broken_glass_dst",
        "wbr_cha_building_a_wall_handrail_w300_h110_aa_clean_dst",
        "wbr_cha_building_a_wall_handrail_w300_h110_aa_deafult_blue_glass",
        "wbr_cha_building_a_wall_handrail_w300_h110_aa_deafult_dst",
        "wbr_cha_building_a_wall_handrail_w600_h110_a_broken_glass_blue_glass_dst",
        "wbr_cha_building_a_wall_handrail_w600_h110_a_broken_glass_deafult_dst",
        "wbr_cha_building_a_wall_handrail_w600_h110_aa_glass_clean_dst",
        "wbr_cha_building_a_wall_handrail_w600_h110_aa_glass_clean_glass_dst",
        "wbr_cha_building_a_wall_handrail_w600_h110_aa_glass_deafult_blue_glass_dst",
        "wbr_cha_building_a_wall_handrail_w600_h110_aa_glass_deafult_dst",
        "wbr_cha_building_a_wall_handrail_w600_h110_aa_glass_dirtier_dst"
    } },
    { [[base\environment\decoration\advertising\digital\ad_digital_stand_large_frame]], {
        "ground_advertising_stand_a_device_dst", "ground_advertising_stand_a_dst",
        "ground_advertising_stand_a_screen_dst", "ground_advertising_stand_b_screen_dst"
    } },
    { [[base\environment\decoration\advertising\frames\advertising_lifted]], {
        "advertising_lifted_a_horizontal_frame_dst", "advertising_lifted_a_horizontal_plexiglass_dst",
        "advertising_lifted_a_vertical_dst", "advertising_lifted_a_vertical_plexiglass_dst",
        "advertising_lifted_a_vertical_plexiglass_small_dst", "advertising_lifted_a_vertical_small_dst"
    } },
    { [[base\environment\decoration\advertising\holograms\common]], {
        "corporation_d_arasaka_holo", "ncpd_statue_vdr"
    } },
    { [[base\environment\decoration\advertising\holograms]], {
        "hologram_light_beam", "holograms_burger_a", "mixed_street_food_l_pizza_whole_spin"
    } },
    { [[base\environment\decoration\advertising\signage\corporation]], {
        "cityscape_b_holo_achilles", "cityscape_b_holo_masamune", "corporation_b_orbital_air_big"
    } },
    { [[base\environment\decoration\advertising\signage\japan_town]], {
        "japan_town_round_animated_commercial_a", "japan_town_round_animated_commercial_a_small",
        "japan_town_round_animated_commercial_b", "japan_town_round_animated_commercial_barrel",
        "japan_town_round_animated_commercial_c", "japan_town_round_animated_commercial_d",
        "japan_town_round_animated_commercial_e", "japan_town_round_animated_commercial_e_small",
        "japan_town_round_animated_commercial_f", "japan_town_round_animated_commercial_f_lights",
        "japan_town_round_animated_commercial_f_small", "japan_town_round_animated_commercial_small_a",
        "japan_town_round_animated_commercial_small_b", "japan_town_round_animated_commercial_small_c",
        "japan_town_round_animated_commercial_small_d", "rancho_corronado_round_animated_commercial_e"
    } },
    { [[base\environment\decoration\advertising\signage\neon_japanese_text]], {
        "neon_kiroshi_optics_logo", "neon_kiroshi_optics_logo_int"
    } },
    { [[base\environment\decoration\containers\barrel\drum]], {
        "barrel_drum_a_trash_a_phx", "barrel_drum_a_trash_b_phx", "barrel_drum_a_trash_c_phx"
    } },
    { [[base\environment\decoration\containers\baskets\laundry_basket]], {
        "laundry_basket_a_empty_dst", "laundry_basket_a_full_a_dst", "laundry_basket_a_stack_a_dst"
    } },
    { [[base\environment\decoration\containers\exotic\chinese_pottery]], {
        "chinese_pottery_a_cover_a_dst", "chinese_pottery_a_dst_deafult", "chinese_pottery_a_dst_e3_trailer",
        "chinese_pottery_b_bowl_dst", "chinese_pottery_c_bowl_dst", "chinese_pottery_d_jar_dst",
        "chinese_pottery_e_jar_dst", "chinese_pottery_f_jar_dst"
    } },
    { [[base\environment\decoration\containers\planter\planter_large\_dst\planter_exterior_huge_a_v2_dst]], {
        "planter_exterior_huge_a_v2_down_dst_ent", "planter_exterior_huge_a_v2_mid_dst_ent",
        "planter_exterior_huge_a_v2_up_dst_ent"
    } },
    { [[base\environment\decoration\containers\planter\planter_large\_dst\planter_exterior_huge_b_dst]], {
        "planter_exterior_huge_b_down_dst_ent", "planter_exterior_huge_b_mid_dst_ent",
        "planter_exterior_huge_b_up_dst_ent"
    } },
    { [[base\environment\decoration\containers\planter\planter_large\_dst\planter_exterior_medium_a_dst]], {
        "planter_exterior_medium_a_down_dst_ent", "planter_exterior_medium_a_mid_dst",
        "planter_exterior_medium_a_top_dst"
    } },
    { [[base\environment\decoration\containers\planter\planter_large\_dst\planter_exterior_medium_b_dst]], {
        "planter_exterior_medium_b_dst_ent"
    } },
    { [[base\environment\decoration\containers\planter\planter_large\_dst]], {
        "planter_exterior_medium_c_dst", "planter_exterior_small_b_dst"
    } },
    { [[base\environment\decoration\containers\planter\planter_large\_dst\planter_exterior_medium_c_dst]], {
        "planter_exterior_medium_c_dst_ent"
    } },
    { [[base\environment\decoration\containers\planter\planter_large\_dst\planter_exterior_medium_g_helper_dst]], {
        "planter_exterior_medium_g_helper_dst_ent"
    } },
    { [[base\environment\decoration\containers\planter\planter_large\_dst\planter_exterior_small_a_v2_dst]], {
        "planter_exterior_small_a_v2_dst_down_ent", "planter_exterior_small_a_v2_mid_dst_ent",
        "planter_exterior_small_a_v2_up_dst_ent"
    } },
    { [[base\environment\decoration\containers\planter\planter_large\_dst\planter_exterior_small_a_v3_dst]], {
        "planter_exterior_small_a_v3_down_dst_ent", "planter_exterior_small_a_v3_mid_dst_ent",
        "planter_exterior_small_a_v3_up_dst_ent"
    } },
    { [[base\environment\decoration\containers\planter\planter_large\_dst\planter_exterior_small_b_dst]], {
        "planter_exterior_small_b_default_dst_ent", "planter_exterior_small_b_dst_ent",
        "planter_exterior_small_b_dst_marble_dst"
    } },
    { [[base\environment\decoration\containers\planter\planter_large\_dst\planter_h_long_v1_dst]], {
        "planter_h_long_v1_dslvs_dst_ent", "planter_h_long_v1_dst_ent"
    } },
    { [[base\environment\decoration\containers\planter\planter_large\_dst\planter_h_long_v3_dst]], {
        "planter_h_long_v3_down_dst_ent", "planter_h_long_v3_up_dst_ent"
    } },
    { [[base\environment\decoration\containers\planter\planter_large\_dst\planter_h_long_v4_dst]], {
        "planter_h_long_v4_down_dst_ent", "planter_h_long_v4_up_dst_ent"
    } },
    { [[base\environment\decoration\containers\planter\planter_large\_dst\planter_h_square_v2_dst]], {
        "planter_exterior_small_b_default_scaled+02xy_ent", "planter_exterior_small_b_dst_scaled+02xy_ent",
        "planter_h_square_v2_dst_ent"
    } },
    { [[base\environment\decoration\containers\planter\planter_large\_dst\planter_large_a_dst]], {
        "planter_large_a_dst_ent"
    } },
    { [[base\environment\decoration\containers\planter\planter_large\_dst\planter_large_a_tall_dst]], {
        "planter_large_a_tall_dst"
    } },
    { [[base\environment\decoration\containers\planter\planter_large\_dst\rooftop_gardens_b_center_v1_dst]], {
        "rooftop_gardens_b_center_v1_down_dst_ent", "rooftop_gardens_b_center_v1_up_dst_ent"
    } },
    { [[base\environment\decoration\containers\planter\planter_large_02\_dst\planter_large_02_big_short_dst]], {
        "planter_large_02_big_short_dst"
    } },
    { [[base\environment\decoration\containers\planter\planter_large_02\_dst\planter_large_02_straight_beefy_dst]], {
        "planter_large_02_straight_beefy_dst_ent"
    } },
    { [[base\environment\decoration\containers\planter\small_city_planter\_dst]], {
        "small_city_planter", "small_city_planter_a_dst_ent"
    } },
    { [[base\environment\decoration\containers\tanks\fish_tank_a]], {
        "fish_in_tank_color", "fish_in_tank_color_big", "fish_in_tank_color_medium", "fish_in_tank_color_medium_holo",
        "fish_in_tank_color_medium_v2"
    } },
    { [[base\environment\decoration\containers\vases\arasaka_vase_glow_01]], {
        "arasaka_branch_glow_01_a_dst", "arasaka_branch_glow_01_b_dst", "arasaka_vase_glow_01_a_dst_deafult",
        "arasaka_vase_glow_01_a_dst_pink_glow", "arasaka_vase_glow_01_a_dst_pink_off",
        "arasaka_vase_glow_01_a_dst_red_glow", "arasaka_vase_glow_01_a_dst_red_off",
        "arasaka_vase_glow_01_b_dst_deafult", "arasaka_vase_glow_01_b_dst_pink_glow",
        "arasaka_vase_glow_01_b_dst_pink_off", "arasaka_vase_glow_01_b_dst_red_glow",
        "arasaka_vase_glow_01_b_dst_red_off"
    } },
    { [[base\environment\decoration\cp77_logo]], {
        "2077_animated", "2077_glitch", "cp77_logo_yellow", "cp_77_logo_blue"
    } },
    { [[base\environment\decoration\doors\single\door_single_swinging_gate]], {
        "door_single_swinging_gate_b"
    } },
    { [[base\environment\decoration\electronics\appliances\ceiling_fan]], {
        "ceiling_fan_a_short_spinning", "ceiling_fan_a_short_spinning_atlantis", "ceiling_fan_a_short_spinning_off",
        "ceiling_fan_a_spinning", "ceiling_fan_a_spinning_bright", "ceiling_fan_a_spinning_cyan",
        "ceiling_fan_a_spinning_off", "ceiling_fan_a_spinning_on"
    } },
    { [[base\environment\decoration\electronics\devices\screen_device\appearances]], {
        "monitor_b_01", "monitor_b_01_red", "monitor_b_01_red_broken", "monitor_b_02", "monitor_b_02_red",
        "monitor_b_03", "monitor_b_03_red", "monitor_b_03_red_broken", "monitor_b_04", "monitor_b_04_red",
        "monitor_b_04_red_broken", "monitor_b_05", "monitor_b_05_red", "monitor_b_05_red_broken", "monitor_b_blank"
    } },
    { [[base\environment\decoration\electronics\devices\screen_device]], {
        "monitor_a", "monitor_a_2", "monitor_a_disabled", "monitor_a_vertical", "monitor_a_vertical_warm", "monitor_b",
        "monitor_b_vertical", "monitor_c", "monitor_c_vertical", "monitor_d", "monitor_d_vertical",
        "q110_maglev_monitor_square_01", "q110_maglev_monitor_square_02", "q110_maglev_monitor_square_03",
        "q110_maglev_monitor_tall_01", "q110_maglev_monitor_tall_02", "q110_maglev_monitor_wide_01",
        "q110_maglev_monitor_wide_02"
    } },
    { [[base\environment\decoration\electronics\service\drop_point]], {
        "drop_point_b", "drop_point_c", "drop_point_e"
    } },
    { [[base\environment\decoration\food\drinks\drink_bottle\_destructible]], {
        "drink_bottle_e_beer_dst"
    } },
    { [[base\environment\decoration\furniture\industrial\industrial_cabinet]], {
        "industrial_cabinet_b_phx_b"
    } },
    { [[base\environment\decoration\furniture\living_room\poor_residential_chair]], {
        "poor_residential_chair_a_dst"
    } },
    { [[base\environment\decoration\furniture\outdoor\outdoor_bench\outdoor_bench_a_dst]], {
        "outdoor_bench_a_dst_ent", "outdoor_bench_a_v2_dst_ent", "outdoor_bench_a_v3_dst_ent",
        "outdoor_bench_a_v4_dst_ent"
    } },
    { [[base\environment\decoration\furniture\outdoor\poor_utility_chair]], {
        "poor_utility_chair_c_dst", "poor_utility_chair_d_blue_dst", "poor_utility_chair_d_red_dst",
        "poor_utility_chair_d_white_dst", "poor_utility_chair_e_folded_dst"
    } },
    { [[base\environment\decoration\furniture\outdoor\poor_utility_stool]], {
        "poor_utility_stool_c_dst"
    } },
    { [[base\environment\decoration\furniture\outdoor\poor_utility_table]], {
        "poor_utility_table_c_white_dst", "poor_utility_table_d_dst"
    } },
    { [[base\environment\decoration\garbage\bins\industrial_trash_can]], {
        "industrial_trash_can_c_dst"
    } },
    { [[base\environment\decoration\industrial\equipment\forklift]], {
        "forklift_a_phx", "forklift_b_phx"
    } },
    { [[base\environment\decoration\industrial\equipment\gas_pump\appearances]], {
        "gas_pump_a", "gas_pump_a_clean", "gas_pump_a_green", "gas_pump_a_q103", "gas_pump_a_red", "gas_pump_b"
    } },
    { [[base\environment\decoration\lighting\industrial\fluorescent_light]], {
        "fluorescent_light_b_flicker", "fluorescent_light_device"
    } },
    { [[base\environment\decoration\lighting\lanterns\japanese_lantern]], {
        "japanese_lantern_a_phx", "japanese_lantern_a_phx_off", "japanese_lantern_b_phx",
        "japanese_lantern_b_phx_emissive", "japanese_lantern_c_big_phx", "japanese_lantern_c_phx",
        "japanese_lantern_d_phx", "japanese_lantern_d_phx_off", "japanese_lantern_e_phx"
    } },
    { [[base\environment\decoration\lighting\residential\wall_lamps]], {
        "wall_lamp_a_device"
    } },
    { [[base\environment\decoration\lighting\street\street_lamp\destruction]], {
        "street_lamp_a_dst", "street_lamp_a_glen_dst", "street_lamp_b_dst", "street_lamp_c_dst", "street_lamp_d_dst",
        "street_lamp_e_dst", "street_lamp_e_long_dst", "street_lamp_e_short_dst", "street_lamp_f_dst",
        "street_lamp_g_dst", "street_lamp_g_top_cc_dst", "street_lamp_h_dst", "street_lamp_h_tall_dst",
        "street_lamp_j_vdr_v1_dst", "street_lamp_neomilitary_a_dst"
    } },
    { [[base\environment\decoration\misc\hanging\air_freshener]], {
        "air_freshener_a", "air_freshener_b"
    } },
    { [[base\environment\decoration\misc\sculptures\chinese_sculpture_small\_destruction]], {
        "chinese_sculpture_small_c_dst"
    } },
    { [[base\environment\decoration\misc\various\church_wooden_bench]], {
        "church_wooden_bench_a_dst"
    } },
    { [[base\environment\decoration\misc\various\flamingo_garden_01]], {
        "flamingo_garden_01_a_dst", "flamingo_garden_01_a_dst_emissive", "flamingo_garden_01_b_dst",
        "flamingo_garden_02_a_dst", "flamingo_garden_02_b_dst", "flamingo_garden_02_c_dst"
    } },
    { [[base\environment\decoration\public_utility\elevator\construction_elevator\appearances]], {
        "construction_elevator_cabin_appearance", "construction_elevator_cabin_appearance_nograte"
    } },
    { [[base\environment\decoration\public_utility\roadblock\blockade\destruction]], {
        "blockade_a_dst", "blockade_b_dst", "blockade_c_broken_dst", "blockade_d_destr", "blockade_e_dst",
        "blockade_f_dst", "blockade_g_dst", "blockade_h_dst", "blockade_i_dst"
    } },
    { [[base\environment\decoration\public_utility\signages\street_sign\destruction]], {
        "street_sign_d_am_dst", "street_sign_d_dst"
    } },
    { [[base\environment\decoration\public_utility\vents\ventilation_fan]], {
        "ventilation_fan_12m_propeller", "ventilation_fan_150cm_propeller_back",
        "ventilation_fan_150cm_propeller_front", "ventilation_fan_300cm", "ventilation_fan_3m_propeller_front",
        "ventilation_fan_48m_propeller", "ventilation_fan_6m_propeller_back", "ventilation_fan_6m_propeller_front",
        "ventilation_fan_720cm_propeller"
    } },
    { [[base\environment\decoration\public_utility\vents\ventilation_rooftop_large]], {
        "ventilation_fan_fast", "ventilation_fan_slow"
    } },
    { [[base\environment\decoration\public_utility\vents\ventilation_rooftop_large_01]], {
        "ventilation_rooftop_large_01_b_addon_fan_a_blades", "ventilation_rooftop_large_01_c"
    } },
    { [[base\environment\decoration\public_utility\vents\ventilation_shaft_01]], {
        "ventilation_shaft_01_y_fan_front", "ventilation_shaft_01_y_fan_rear"
    } },
    { [[base\environment\decoration\small_shops\stands\mannequin_real\generated\head]], {
        "h0_009_wa_c__young", "h0_074_ma_c__wa_009"
    } },
    { [[base\environment\decoration\small_shops\stands\mannequin_real]], {
        "mannequin_real_man_a", "mannequin_real_man_a_censored", "mannequin_real_woman_a",
        "mannequin_real_woman_a_censored"
    } },
    { [[base\environment\decoration\textiles\curtains\industrial_curtain]], {
        "industrial_curtain_a", "industrial_curtain_b", "industrial_curtain_c", "industrial_curtain_d",
        "industrial_curtain_door", "industrial_curtain_e", "industrial_curtain_f"
    } },
    { [[base\environment\decoration\textiles\curtains\window_foil]], {
        "window_foil_a", "window_foil_a_no_light", "window_foil_b", "window_foil_b_no_light"
    } },
    { [[base\environment\decoration\toys\adult\sextoys]], {
        "sextoy_a_dildo_double_c"
    } },
    { [[base\environment\decoration\unique\npc_cane]], {
        "npc_cane_a"
    } },
    { [[base\environment\decoration\unique\ow\maglev_train]], {
        "maglev_train_a_lamp_interactive"
    } },
    { [[base\environment\decoration\unique\photomode\popcorn_prop_a]], {
        "int_unique_001__popcorn_prop_a"
    } },
    { [[base\environment\decoration\unique\photomode\popcorn_prop_a\int_unique_001__popcorn_prop_a]], {
        "int_unique_001__popcorn_prop_a_part"
    } },
    { [[base\environment\decoration\unique\quest\arcade_game_roach_race]], {
        "roach_race_reward_box"
    } },
    { [[base\environment\decoration\unique\quest\q000\q000_vr_tutorial]], {
        "q000_vr_moving_block_01", "q000_vr_moving_block_02", "q000_vr_moving_light_01", "q000_vr_moving_light_02",
        "q000_vr_moving_light_03", "q000_vr_moving_plate_01", "q000_vr_moving_plate_02", "q000_vr_moving_plate_03",
        "q000_vr_moving_plate_04", "q000_vr_moving_plate_05", "q000_vr_moving_plate_06",
        "q000_vr_moving_plate_large_01", "q000_vr_moving_plate_large_02", "q000_vr_moving_plate_large_03",
        "q000_vr_tutorial_logo_militech_spinning", "vr_plate_moving_01"
    } },
    { [[base\environment\decoration\unique\quest\q114_nightcorp_tunnel_gate]], {
        "q114_nightcorp_tunnel_gate_a_damaged_dst"
    } },
    { [[base\environment\decoration\unique\quest\q201_q203]], {
        "q201_q203_earth_globe"
    } },
    { [[base\environment\decoration\unique\quest\sq006_antenna]], {
        "sq006_antenna"
    } },
    { [[base\environment\ld_kit\_destructible]], {
        "ld_bottle_dst", "ld_crate_dst"
    } },
    { [[base\environment\ld_kit]], {
        "marker_blue", "marker_blue_small", "marker_pink", "marker_pink_small", "marker_red", "marker_red_small",
        "marker_yellow", "marker_yellow_small"
    } },
    { [[base\environment\quests\q115_afterlife]], {
        "q115_bar_light_a", "q115_bar_light_b", "q115_bar_light_c", "q115_bar_light_d", "q115_bar_light_e",
        "q115_bar_light_f", "q115_bar_sign"
    } },
    { [[base\environment\street\westbrook\japan_town]], {
        "jt_elevator_a"
    } },
    { [[base\environment\vegetation\palms\fan_palm\_destructible\fan_palm_low_a_fall_dst]], {
        "fan_palm_low_a_fall_dst"
    } },
    { [[base\gameplay\devices\activated\base]], {
        "activated_transform_base", "activated_trap_base"
    } },
    { [[base\gameplay\devices\activated\cover]], {
        "activated_cover", "activated_cover_billboard", "activated_cover_retractable_ad_vertical"
    } },
    { [[base\gameplay\devices\activated\distraction]], {
        "activated_distraction_air_conditioner", "activated_distraction_base", "activated_distraction_crane",
        "activated_distraction_crane_small", "activated_distraction_dancing_water_tube", "activated_distraction_grill",
        "activated_distraction_industrial_arm", "activated_distraction_industrial_arm_small",
        "activated_distraction_smoke_generator"
    } },
    { [[base\gameplay\devices\activated\distraction\appearances]], {
        "car_lift_a", "grill_bare", "grill_black", "grill_clean", "grill_default", "robotic_arm_1",
        "robotic_arm_delamain", "robotic_arm_worn_out_appearance"
    } },
    { [[base\gameplay\devices\activated\distraction\custom_appearances]], {
        "air_conditioner_roof"
    } },
    { [[base\gameplay\devices\activated\trap]], {
        "activated_trap_car_falling", "activated_trap_car_lift", "activated_trap_catwalk", "activated_trap_crates_wall",
        "activated_trap_crates_wall_directional"
    } },
    { [[base\gameplay\devices\activated\trap\appearances]], {
        "activated_trap_catwalk_appearance"
    } },
    { [[base\gameplay\devices\activated\traversal]], {
        "activated_movable_transform", "activated_ramp", "activated_traversal_window"
    } },
    { [[base\gameplay\devices\activated\traversal\appearances]], {
        "vending_machine_appearance"
    } },
    { [[base\gameplay\devices\advertising]], {
        "bilboard_device_base", "retractable_ad_horizontal", "retractable_ad_horizontal_q110",
        "retractable_ad_vertical", "retractable_ad_vertical_q110", "retractable_ad_vertical_small",
        "sliding_ad_horizontal"
    } },
    { [[base\gameplay\devices\advertising\bilboard_devices\appearences]], {
        "billboard_base"
    } },
    { [[base\gameplay\devices\advertising\bilboard_devices]], {
        "billboard_16x9", "billboard_1x1", "billboard_1x3_3", "billboard_21x9", "billboard_3_3x1", "billboard_3x4",
        "billboard_4x3", "billboard_9x16", "billboard_9x16_small", "billboard_9x21"
    } },
    { [[base\gameplay\devices\advertising\bilboard_devices\destructible]], {
        "ad_horizontal", "ad_vertical", "ad_vertical_no_frame", "ad_vertical_q302", "ad_vertical_small",
        "ad_vertical_small_single", "ad_vertical_street"
    } },
    { [[base\gameplay\devices\advertising\bilboard_devices\kiosk]], {
        "small_vending_machine_a_straight", "small_vending_machine_b_tapered"
    } },
    { [[base\gameplay\devices\advertising\digital\billboards]], {
        "arasaka_tower_lobby_screen_a", "digital_billboard_10_33", "digital_billboard_16_9", "digital_billboard_1_1",
        "digital_billboard_21_9", "digital_billboard_33_10", "digital_billboard_33_10_konpeki", "digital_billboard_3_1",
        "digital_billboard_3_4", "digital_billboard_4_3", "digital_billboard_9_16", "digital_billboard_9_21",
        "vending_machines_21x9"
    } },
    { [[base\gameplay\devices\advertising\digital\digital_stand_frame]], {
        "afterlife_billboard_a", "afterlife_billboard_b", "digital_stand_frame_3x4_a",
        "digital_stand_frame_3x4_a_gi_off", "digital_stand_frame_3x4_a_gi_off_backlight_off",
        "digital_stand_frame_9x16_a", "digital_stand_frame_9x16_b", "digital_stand_frame_9x16_b_backlight_off",
        "digital_stand_frame_9x16_b_gi_off"
    } },
    { [[base\gameplay\devices\advertising\digital\entropy]], {
        "advertising_lifted_a_horizontal_h_100_w_300", "advertising_lifted_a_horizontal_h_100_w_300_single",
        "advertising_lifted_a_horizontal_h_90_w_210", "advertising_lifted_a_horizontal_h_90_w_210_single",
        "advertising_lifted_a_vertical_h_230_w_140", "advertising_lifted_a_vertical_h_230_w_140_single",
        "advertising_lifted_a_vertical_h_300_w_150", "advertising_lifted_a_vertical_h_300_w_150_single",
        "advertising_lifted_a_vertical_small", "entropy_1x1_a_single_sided_light", "entropy_digital_billboard_16x9_a",
        "entropy_digital_billboard_16x9_b", "entropy_digital_billboard_16x9_c", "entropy_digital_billboard_16x9_d",
        "entropy_digital_billboard_16x9_e", "entropy_digital_billboard_16x9_f", "entropy_digital_billboard_1x1_a",
        "entropy_digital_billboard_1x1_a_single", "entropy_digital_billboard_1x1_b",
        "entropy_digital_billboard_1x1_b_single", "entropy_digital_billboard_1x1_c",
        "entropy_digital_billboard_1x1_c_single", "entropy_digital_billboard_1x1_d",
        "entropy_digital_billboard_1x1_d_single", "entropy_digital_billboard_1x1_e",
        "entropy_digital_billboard_1x1_e_single", "entropy_digital_billboard_1x1_f",
        "entropy_digital_billboard_1x3_3_a", "entropy_digital_billboard_1x3_3_a_single",
        "entropy_digital_billboard_1x3_3_b", "entropy_digital_billboard_1x3_3_b_single",
        "entropy_digital_billboard_1x3_3_c", "entropy_digital_billboard_1x3_3_c_single",
        "entropy_digital_billboard_1x3_3_d", "entropy_digital_billboard_1x3_3_e",
        "entropy_digital_billboard_1x3_3_e_single", "entropy_digital_billboard_1x3_3_f",
        "entropy_digital_billboard_1x3_3_f_big", "entropy_digital_billboard_1x3_3_f_single",
        "entropy_digital_billboard_21x9_a", "entropy_digital_billboard_21x9_b", "entropy_digital_billboard_21x9_c",
        "entropy_digital_billboard_21x9_d", "entropy_digital_billboard_21x9_e", "entropy_digital_billboard_21x9_f",
        "entropy_digital_billboard_21x9_ff", "entropy_digital_billboard_3_3x1_a", "entropy_digital_billboard_3_3x1_b",
        "entropy_digital_billboard_3_3x1_c", "entropy_digital_billboard_3_3x1_d", "entropy_digital_billboard_3_3x1_e",
        "entropy_digital_billboard_3_3x1_f_x5", "entropy_digital_billboard_3_3x1_small_a",
        "entropy_digital_billboard_3_3x1_small_b", "entropy_digital_billboard_3x4_a",
        "entropy_digital_billboard_3x4_a_single", "entropy_digital_billboard_3x4_b", "entropy_digital_billboard_3x4_c",
        "entropy_digital_billboard_3x4_c_single", "entropy_digital_billboard_3x4_d",
        "entropy_digital_billboard_3x4_d_single", "entropy_digital_billboard_3x4_e",
        "entropy_digital_billboard_3x4_e_single", "entropy_digital_billboard_3x4_f",
        "entropy_digital_billboard_3x4_f_single", "entropy_digital_billboard_4x3_a", "entropy_digital_billboard_4x3_b",
        "entropy_digital_billboard_4x3_c", "entropy_digital_billboard_4x3_d", "entropy_digital_billboard_4x3_e",
        "entropy_digital_billboard_4x3_f", "entropy_digital_billboard_4x3_fx2_jt",
        "entropy_digital_billboard_4x3_small_a", "entropy_digital_billboard_9x16_a",
        "entropy_digital_billboard_9x16_a_single", "entropy_digital_billboard_9x16_a_sts_wat_kab_06",
        "entropy_digital_billboard_9x16_b", "entropy_digital_billboard_9x16_b_single",
        "entropy_digital_billboard_9x16_c", "entropy_digital_billboard_9x16_d", "entropy_digital_billboard_9x16_e",
        "entropy_digital_billboard_9x16_f", "entropy_digital_billboard_9x21_a", "entropy_digital_billboard_9x21_b",
        "entropy_digital_billboard_9x21_c", "entropy_digital_billboard_9x21_d",
        "entropy_digital_billboard_9x21_d_single", "entropy_digital_billboard_9x21_e",
        "entropy_digital_billboard_9x21_e_single", "entropy_digital_billboard_9x21_f",
        "entropy_digital_billboard_9x21_f_single", "entropy_digital_billboard_9x21_f_single_x5"
    } },
    { [[base\gameplay\devices\advertising\digital\frame]], {
        "billboard_frame_16x9_a", "billboard_frame_16x9_b", "billboard_frame_16x9_c", "billboard_frame_16x9_d",
        "billboard_frame_16x9_e", "billboard_frame_16x9_f", "billboard_frame_16x9_f_small_a",
        "billboard_frame_16x9_f_small_b", "billboard_frame_1x1_a", "billboard_frame_1x1_b", "billboard_frame_1x1_c",
        "billboard_frame_1x1_d", "billboard_frame_1x1_e", "billboard_frame_1x1_f", "billboard_frame_1x3_3_a",
        "billboard_frame_1x3_3_b", "billboard_frame_1x3_3_c", "billboard_frame_1x3_3_d", "billboard_frame_1x3_3_e",
        "billboard_frame_1x3_3_f", "billboard_frame_21x9_a", "billboard_frame_21x9_b", "billboard_frame_21x9_c",
        "billboard_frame_21x9_d", "billboard_frame_21x9_e", "billboard_frame_21x9_f", "billboard_frame_3_3x1_a",
        "billboard_frame_3_3x1_b", "billboard_frame_3_3x1_c", "billboard_frame_3_3x1_d", "billboard_frame_3_3x1_e",
        "billboard_frame_3_3x1_f", "billboard_frame_3_3x1_small_a", "billboard_frame_3_3x1_small_b",
        "billboard_frame_3_3x1_small_c", "billboard_frame_3_3x1_small_d", "billboard_frame_3_3x1_small_d_off",
        "billboard_frame_3_3x1_small_e", "billboard_frame_3x4_a", "billboard_frame_3x4_b", "billboard_frame_3x4_c",
        "billboard_frame_3x4_d", "billboard_frame_3x4_e", "billboard_frame_3x4_f", "billboard_frame_4x3_a",
        "billboard_frame_4x3_b", "billboard_frame_4x3_c", "billboard_frame_4x3_d", "billboard_frame_4x3_e",
        "billboard_frame_4x3_f", "billboard_frame_4x3_small_a", "billboard_frame_9x16_a", "billboard_frame_9x16_b",
        "billboard_frame_9x16_c", "billboard_frame_9x16_d", "billboard_frame_9x16_e", "billboard_frame_9x16_f",
        "billboard_frame_9x21_a", "billboard_frame_9x21_b", "billboard_frame_9x21_c", "billboard_frame_9x21_d",
        "billboard_frame_9x21_e", "billboard_frame_9x21_f", "billboard_frame_9x21_huge_a"
    } },
    { [[base\gameplay\devices\advertising\digital\kitsch]], {
        "kitsch_digital_billboard_16x9_a", "kitsch_digital_billboard_16x9_a_v2", "kitsch_digital_billboard_16x9_b",
        "kitsch_digital_billboard_16x9_c", "kitsch_digital_billboard_16x9_d", "kitsch_digital_billboard_16x9_e",
        "kitsch_digital_billboard_16x9_f", "kitsch_digital_billboard_16x9_f_big", "kitsch_digital_billboard_1x1_a",
        "kitsch_digital_billboard_1x1_a_single", "kitsch_digital_billboard_1x1_b",
        "kitsch_digital_billboard_1x1_b_single", "kitsch_digital_billboard_1x1_c", "kitsch_digital_billboard_1x1_d",
        "kitsch_digital_billboard_1x1_e", "kitsch_digital_billboard_1x1_f", "kitsch_digital_billboard_1x1_f_big",
        "kitsch_digital_billboard_1x3_3_a", "kitsch_digital_billboard_1x3_3_b", "kitsch_digital_billboard_1x3_3_c",
        "kitsch_digital_billboard_1x3_3_d", "kitsch_digital_billboard_1x3_3_e", "kitsch_digital_billboard_1x3_3_f",
        "kitsch_digital_billboard_1x3_3_f_big", "kitsch_digital_billboard_1x3_3_f_ma_07",
        "kitsch_digital_billboard_21x9_a", "kitsch_digital_billboard_21x9_b", "kitsch_digital_billboard_21x9_c",
        "kitsch_digital_billboard_21x9_d", "kitsch_digital_billboard_21x9_e", "kitsch_digital_billboard_21x9_f",
        "kitsch_digital_billboard_21x9_f_big", "kitsch_digital_billboard_3_3x1_a",
        "kitsch_digital_billboard_3_3x1_a_short_radius_light", "kitsch_digital_billboard_3_3x1_b",
        "kitsch_digital_billboard_3_3x1_c", "kitsch_digital_billboard_3_3x1_d", "kitsch_digital_billboard_3_3x1_e",
        "kitsch_digital_billboard_3_3x1_f", "kitsch_digital_billboard_3_3x1_f_big",
        "kitsch_digital_billboard_3_3x1_small_a", "kitsch_digital_billboard_3x4_a",
        "kitsch_digital_billboard_3x4_a_single", "kitsch_digital_billboard_3x4_b", "kitsch_digital_billboard_3x4_c",
        "kitsch_digital_billboard_3x4_c_single", "kitsch_digital_billboard_3x4_d", "kitsch_digital_billboard_3x4_e",
        "kitsch_digital_billboard_3x4_f", "kitsch_digital_billboard_3x4_f_big", "kitsch_digital_billboard_4x3_a",
        "kitsch_digital_billboard_4x3_b", "kitsch_digital_billboard_4x3_c", "kitsch_digital_billboard_4x3_d",
        "kitsch_digital_billboard_4x3_e", "kitsch_digital_billboard_4x3_f", "kitsch_digital_billboard_4x3_small_a",
        "kitsch_digital_billboard_9x16_a", "kitsch_digital_billboard_9x16_a_single", "kitsch_digital_billboard_9x16_b",
        "kitsch_digital_billboard_9x16_c", "kitsch_digital_billboard_9x16_d", "kitsch_digital_billboard_9x16_e",
        "kitsch_digital_billboard_9x16_f", "kitsch_digital_billboard_9x21_a", "kitsch_digital_billboard_9x21_b",
        "kitsch_digital_billboard_9x21_c", "kitsch_digital_billboard_9x21_d", "kitsch_digital_billboard_9x21_e",
        "kitsch_digital_billboard_9x21_f", "kitsch_digital_billboard_9x21_f_big", "kitsch_digital_billboard_9x21_g",
        "poor_digital_billboard_h_170_w_300", "poor_digital_billboard_h_230_w_140",
        "poor_digital_billboard_h_265_w_150", "poor_digital_billboard_h_265_w_150_single"
    } },
    { [[base\gameplay\devices\advertising\digital\neokitsch]], {
        "neokitsch_digital_billboard_1x3_3_h", "neokitsch_digital_billboard_21x9_c",
        "neokitsch_digital_billboard_9x16_a"
    } },
    { [[base\gameplay\devices\advertising\digital\neomilitary]], {
        "neomilitary_digital_billboard_16x9_a", "neomilitary_digital_billboard_16x9_b",
        "neomilitary_digital_billboard_16x9_c", "neomilitary_digital_billboard_16x9_d",
        "neomilitary_digital_billboard_16x9_e", "neomilitary_digital_billboard_16x9_f",
        "neomilitary_digital_billboard_1x1_a", "neomilitary_digital_billboard_1x1_arasaka_single",
        "neomilitary_digital_billboard_1x1_b", "neomilitary_digital_billboard_1x1_b_single",
        "neomilitary_digital_billboard_1x1_c", "neomilitary_digital_billboard_1x1_d",
        "neomilitary_digital_billboard_1x1_e", "neomilitary_digital_billboard_1x1_f",
        "neomilitary_digital_billboard_1x3_3_a", "neomilitary_digital_billboard_1x3_3_b",
        "neomilitary_digital_billboard_1x3_3_c", "neomilitary_digital_billboard_1x3_3_d",
        "neomilitary_digital_billboard_1x3_3_e", "neomilitary_digital_billboard_1x3_3_f",
        "neomilitary_digital_billboard_1x3_3_g", "neomilitary_digital_billboard_1x3_3_h",
        "neomilitary_digital_billboard_1x3_3_h_single", "neomilitary_digital_billboard_1x3_3_i",
        "neomilitary_digital_billboard_1x3_3_j", "neomilitary_digital_billboard_1x3_3_k",
        "neomilitary_digital_billboard_21x9_a", "neomilitary_digital_billboard_21x9_b",
        "neomilitary_digital_billboard_21x9_c", "neomilitary_digital_billboard_21x9_d",
        "neomilitary_digital_billboard_21x9_e", "neomilitary_digital_billboard_21x9_f",
        "neomilitary_digital_billboard_3_3x1_a", "neomilitary_digital_billboard_3_3x1_b",
        "neomilitary_digital_billboard_3_3x1_c", "neomilitary_digital_billboard_3_3x1_d",
        "neomilitary_digital_billboard_3_3x1_e", "neomilitary_digital_billboard_3_3x1_f",
        "neomilitary_digital_billboard_3_3x1_g", "neomilitary_digital_billboard_3_3x1_h",
        "neomilitary_digital_billboard_3_3x1_small_a", "neomilitary_digital_billboard_3_3x1_small_b",
        "neomilitary_digital_billboard_3_3x1_small_c", "neomilitary_digital_billboard_3_3x1_small_c_bright_emissive",
        "neomilitary_digital_billboard_3x4_a", "neomilitary_digital_billboard_3x4_b",
        "neomilitary_digital_billboard_3x4_b_single", "neomilitary_digital_billboard_3x4_c",
        "neomilitary_digital_billboard_3x4_d", "neomilitary_digital_billboard_3x4_e",
        "neomilitary_digital_billboard_3x4_f", "neomilitary_digital_billboard_3x4_f_x10_jt",
        "neomilitary_digital_billboard_4x3_a", "neomilitary_digital_billboard_4x3_b",
        "neomilitary_digital_billboard_4x3_c", "neomilitary_digital_billboard_4x3_d",
        "neomilitary_digital_billboard_4x3_e", "neomilitary_digital_billboard_4x3_f",
        "neomilitary_digital_billboard_4x3_f_x4_jt", "neomilitary_digital_billboard_4x3_small_a",
        "neomilitary_digital_billboard_9x16_a", "neomilitary_digital_billboard_9x16_b",
        "neomilitary_digital_billboard_9x16_c", "neomilitary_digital_billboard_9x16_d",
        "neomilitary_digital_billboard_9x16_e", "neomilitary_digital_billboard_9x16_f",
        "neomilitary_digital_billboard_9x16_f_x2point5_jt", "neomilitary_digital_billboard_9x21_a",
        "neomilitary_digital_billboard_9x21_a_single", "neomilitary_digital_billboard_9x21_b",
        "neomilitary_digital_billboard_9x21_c", "neomilitary_digital_billboard_9x21_d",
        "neomilitary_digital_billboard_9x21_e", "neomilitary_digital_billboard_9x21_f",
        "neomilitary_digital_billboard_9x21_g", "rich_digital_billboard_h_170_w_300",
        "rich_digital_billboard_h_230_w_140", "rich_digital_billboard_h_265_w_150"
    } },
    { [[base\gameplay\devices\advertising\digital\rounded]], {
        "billboard_screen_a_explosion_w600_h400", "billboard_screen_a_straight_w300_h400",
        "billboard_screen_a_straight_w300_h800", "billboard_screen_a_straight_w600_h400",
        "billboard_screen_a_straight_w600_h800", "billboard_screen_b_curved_w600_h800",
        "billboard_screen_c_curved_w900_h800"
    } },
    { [[base\gameplay\devices\advertising\digital\screens]], {
        "billboard_screen_3x4_huge_a", "billboard_screen_4x3_huge_a", "billboard_screen_9x16_huge_a",
        "billboard_screen_9x16_huge_b", "billboard_screen_9x21_huge_a", "billboard_screen_9x21_huge_b", "screen_16x9_a",
        "screen_16x9_b", "screen_9x16_a", "screen_9x16_a_backlight_off", "screen_huge_a"
    } },
    { [[base\gameplay\devices\apartment_screen]], {
        "apartment_screen_1", "motel_screen_1"
    } },
    { [[base\gameplay\devices\apartment_screen\appearences]], {
        "apartment_holo_screen_a", "apartment_holo_screen_a_w100_h15", "apartment_holo_screen_a_w150_h15",
        "apartment_holo_screen_a_w50_h15", "apartment_screen_a", "apartment_screen_a_w150_h15",
        "apartment_screen_a_w50_h15", "apartment_screen_a_w50_h30", "notell_screen_a_1x1"
    } },
    { [[base\gameplay\devices\arcade_machines\appearences]], {
        "arcade_machine_1", "arcade_machine_2", "arcade_machine_3", "arcade_machine_4", "arcade_machine_5",
        "arcade_machine_6", "pachinko_machine_a"
    } },
    { [[base\gameplay\devices\arcade_machines]], {
        "arcade_machine_1", "arcade_machine_2", "arcade_machine_base", "pachinko_machine"
    } },
    { [[base\gameplay\devices\area_of_effect\areas]], {
        "aoe_area"
    } },
    { [[base\gameplay\devices\area_of_effect\effectors]], {
        "aoe_effector_base", "aoe_effector_netrunner_nest_vent", "aoe_effector_sprinkler"
    } },
    { [[base\gameplay\devices\barbed_wire\appearances]], {
        "barbs_a", "barbs_b", "barbs_c", "barbs_c1", "barbs_d", "barbs_e"
    } },
    { [[base\gameplay\devices\barbed_wire]], {
        "barbed_wire"
    } },
    { [[base\gameplay\devices\binoculars]], {
        "binoculars_guide", "sightseeing_binoculars", "sightseeing_binoculars_camera"
    } },
    { [[base\gameplay\devices\cables]], {
        "cable_6m_highlight", "cable_6m_highlight_thin", "cable_9m_highlight"
    } },
    { [[base\gameplay\devices\confession_booth\appearences]], {
        "kitch_confessional", "kitch_confessional_a", "kitch_confessional_a_v2", "kitch_confessional_a_v3_spotlight"
    } },
    { [[base\gameplay\devices\confession_booth]], {
        "confession_booth_1", "confession_booth_base"
    } },
    { [[base\gameplay\devices\connection_highlight]], {
        "connection_highlight_object_base"
    } },
    { [[base\gameplay\devices\craft]], {
        "generic_disassemblable"
    } },
    { [[base\gameplay\devices\custom]], {
        "ac_unit_explode", "airconditioner_fall_techie", "arasaka_aquarium_distract_netrunner", "big_screen_quickhack",
        "braindance_techie", "cement_bag", "datapad", "disassemble_sheet_metal", "dissasemble_item",
        "dollhouse_hologram_01", "dollhouse_screen_01", "dollhouse_screen_02", "dollhouse_screen_03",
        "driller_controller", "explosive_fire_extinguisher_temp", "explosive_mine", "explosive_mines_crate",
        "fall_over_shelf", "fall_over_shelf_small", "falling_crate", "forklift_car", "forklift_car_flathead",
        "ghost_town_screen_01", "hologram_holosphere", "hologram_module", "keycard_generic_device",
        "konpeki_floor_safe", "manekin_suite_a", "manekin_suite_b", "meat_line_conveyor", "meatbag",
        "mechanical_crane_arm", "medical_screen", "megabuilding_mechanical_platform", "movable_shelf",
        "parade_screen_01", "pressurized_pipe_direct", "pushable_dumpster", "q110_chapel_projector",
        "q112_custom_aoe_effector_pipe", "q113_yorinobu_display_left", "q113_yorinobu_display_middle",
        "q113_yorinobu_display_right", "q115_ice_machine_placeholder", "q115_mainframe",
        "q115_nest_netrunner_distraction", "q115_server", "q116_boss_server_a", "rammable_door", "rammable_door_skewed",
        "spotlight", "sq022_custom_billboard", "sq022_custom_generator", "tap", "tap_modern", "trash_pile_stim",
        "turret_glitched_prop", "v_vending_machine", "ventilation_area_infinite", "vinyl_record_player",
        "weapon_locker"
    } },
    { [[base\gameplay\devices\custom\appearances]], {
        "cement_bag_a", "cement_bag_b", "cement_bag_c"
    } },
    { [[base\gameplay\devices\custom\columbarium]], {
        "columbarium_1"
    } },
    { [[base\gameplay\devices\custom\device_templates\generic_devices]], {
        "engineer_distractor_sound_base", "engineer_distractor_visual_base", "netrunner_distractor_sound_base",
        "netrunner_distractor_visual_base"
    } },
    { [[base\gameplay\devices\custom\distractors]], {
        "electric_fireplace", "electric_shopping_cart", "fireplace_controller", "intercom_new", "metro_lights"
    } },
    { [[base\gameplay\devices\custom\machinery]], {
        "forklift_1", "forklift_hack_moving", "forklift_moveable", "forklift_spiderbot_moving"
    } },
    { [[base\gameplay\devices]], {
        "device_base", "empty_visible_object"
    } },
    { [[base\gameplay\devices\disassemblable]], {
        "maintenance_panel", "vent_disassemblable"
    } },
    { [[base\gameplay\devices\disposal\appearances]], {
        "crate_black", "crate_blue", "crate_blue_dark", "crate_default", "crate_green", "crate_green_dark",
        "crate_green_pale", "crate_grey", "crate_lime", "crate_orange", "crate_orange_b", "crate_red", "crate_teal",
        "crate_teal_b", "crate_white", "crate_yellow", "freezer_dark_clean", "freezer_default",
        "fridge_entropy_default", "fridge_entropy_second", "fridge_kitsch", "fridge_neokitsch_default",
        "fridge_neokitsch_marble", "large_dumpster_a", "large_dumpster_c", "large_dumpter_b", "poor_refrigerator_b",
        "wardrobe_a", "wardrobe_c", "wardrobe_d", "wardrobe_e"
    } },
    { [[base\gameplay\devices\disposal\areas]], {
        "disposal_area"
    } },
    { [[base\gameplay\devices\disposal]], {
        "disaposal_device_crate_one_side", "disposal_broken_car", "disposal_device_base", "disposal_device_chute",
        "disposal_device_crate", "disposal_device_dumpster", "disposal_device_freezer", "disposal_device_fridge",
        "disposal_device_large_dumpster_a", "disposal_device_toilet", "disposal_device_wardrobe"
    } },
    { [[base\gameplay\devices\distractors\ac]], {
        "ventilation_rooftop_large_01_a_comp_a", "ventilation_rooftop_large_01_b",
        "ventilation_rooftop_large_01_b_comp_1", "ventilation_rooftop_large_01_c_comp_a"
    } },
    { [[base\gameplay\devices\distractors\appearances\antenna]], {
        "antenna_large", "antenna_short"
    } },
    { [[base\gameplay\devices\distractors\appearances\coffe_machines]], {
        "coffe_machine_1", "coffe_machine_2", "coffe_machine_3", "coffe_machine_4", "coffe_machine_5",
        "coffe_machine_base"
    } },
    { [[base\gameplay\devices\distractors\appearances\wheel_balancer]], {
        "wheel_balancer_blue", "wheel_balancer_red"
    } },
    { [[base\gameplay\devices\distractors]], {
        "coffe_machine_1", "distr_aquarium", "distr_coffee_machine_c", "distr_water_sprinkler",
        "distraction_device_base", "ditr_coffee_machine_a", "ferris_wheel", "netrunners_nest_control_panel",
        "plate_antenna_large", "wheel_balancer"
    } },
    { [[base\gameplay\devices\doors\base]], {
        "doorbase", "visuals_double_entropy", "visuals_double_entropy_net", "visuals_double_kitsch",
        "visuals_double_kitsch_net", "visuals_elevator_single", "visuals_entropy", "visuals_entropy_net",
        "visuals_kitsch", "visuals_kitsch_net", "workspot_single_hinged_door", "workspot_single_hinged_door_reverse",
        "workspots_shutters", "workspotsdoubledoor", "workspotsgaragedoor", "workspotssingledoor", "workspotswindow"
    } },
    { [[base\gameplay\devices\doors\curtain]], {
        "bathroom_curtain"
    } },
    { [[base\gameplay\devices\doors\custom\bar]], {
        "swing_door_bar_counter_03"
    } },
    { [[base\gameplay\devices\doors\custom\elevator]], {
        "lift_door_no_future_1"
    } },
    { [[base\gameplay\devices\doors\custom\frame]], {
        "fake_door_frame_1", "fake_door_frame_2", "fake_door_frame_3"
    } },
    { [[base\gameplay\devices\doors\custom\global_illumination]], {
        "double_door_gi", "gate_gi", "single_door_gi"
    } },
    { [[base\gameplay\devices\doors\custom\maglev]], {
        "maglev_train_a_car_door_double_sliding_a"
    } },
    { [[base\gameplay\devices\doors\custom\quest\appearances]], {
        "q113_wall_dark_down", "q113_wall_dark_up", "q113_wall_default_down", "q113_wall_default_up",
        "q113_wall_marble_down", "q113_wall_marble_up"
    } },
    { [[base\gameplay\devices\doors\custom\quest]], {
        "arasaka_container_a", "arasaka_tower_tall", "cargo_double_door", "club_toilet_door", "corridor_divider_gate",
        "delamain_sliding_door", "gate_space_station", "kerrys_villa", "q000_corpo_bathroom",
        "q001_slightly_opened_door", "q005_cabin_dex", "q005_door_secret_yorinobu", "q105_dollhouse_glass",
        "q112_safehouse", "q113_hidden_elevator", "q113_sliding_wall", "q115_afterlife_bar_sliding_door",
        "q116_lockdown_gate", "q116_lockdown_gate_small", "q201_room_door", "space_shuttle_a", "space_shuttle_b",
        "sq006_hidden_door"
    } },
    { [[base\gameplay\devices\doors\double_door\appearances]], {
        "custom_konpeki_glass", "entropy_a", "entropy_c", "entropy_c_baremetal", "entropy_h", "entropy_j",
        "entropy_j_v2", "entropy_k", "entropy_k_frosted", "entropy_k_v2", "glass", "kitsch_e", "kitsch_f", "kitsch_g",
        "neokitsch_l", "neokitsch_m", "neomilitary_k", "neomilitary_n", "neomilitary_n_dirty", "neomilitary_n_marble",
        "neomilitary_n_v2", "neomilitary_n_v2_marble", "swinging_a", "swinging_b", "swinging_e", "swinging_e_frosted",
        "swinging_f"
    } },
    { [[base\gameplay\devices\doors\double_door\appearances\decorative]], {
        "entropy_a", "entropy_c", "entropy_c_baremetal", "entropy_h", "entropy_j", "entropy_j_v2", "entropy_k",
        "entropy_k_frosted", "entropy_k_v2", "kitsch_e", "kitsch_f", "kitsch_g", "neokitsch_l", "neokitsch_m",
        "neomilitary_k", "neomilitary_n", "neomilitary_n_dirty", "neomilitary_n_marble", "neomilitary_n_v2",
        "neomilitary_n_v2_marble", "swinging_a", "swinging_b", "swinging_e", "swinging_e_frosted", "swinging_f"
    } },
    { [[base\gameplay\devices\doors\double_door]], {
        "door_double_swinging_a", "door_double_swinging_chapel_b", "double_door_freight_e", "double_door_freight_e_v2",
        "double_door_glass_k", "double_door_glass_k_v2", "double_door_glass_k_v3", "double_door_konpeki_glass",
        "double_door_simple_1", "double_door_sliding_a", "double_door_sliding_c", "double_door_sliding_c_baremetal",
        "double_door_sliding_e", "double_door_sliding_f", "double_door_sliding_g", "double_door_sliding_h",
        "double_door_sliding_j", "double_door_sliding_j_v2", "double_door_sliding_j_v2_solo", "double_door_sliding_l",
        "double_door_sliding_m", "double_door_sliding_n", "double_door_sliding_n_v2", "double_sliding_door_1",
        "glass_double_door"
    } },
    { [[base\gameplay\devices\doors\elevator\appearances]], {
        "door_a", "door_b_arasaka", "door_c_neomilitary", "door_d_kitsch_a"
    } },
    { [[base\gameplay\devices\doors\elevator]], {
        "common_lift_door", "common_lift_door_nofuture", "industrial_lift_door_1", "megabuilding_elevator_double_door"
    } },
    { [[base\gameplay\devices\doors\final]], {
        "double_door", "double_door_decorative", "double_door_hinged", "gate_decorative", "gate_f_decorative",
        "gate_g_decorative", "single_door", "single_door_decorative", "single_door_hinged", "single_door_judy",
        "single_door_techie"
    } },
    { [[base\gameplay\devices\doors\gates\appearances\decorative]], {
        "f_black", "f_blue", "f_default", "f_green", "f_orange", "f_pink", "f_purple", "f_solid_black", "f_solid_blue",
        "f_solid_default", "f_solid_green", "f_solid_orange", "f_solid_pink", "f_solid_purple", "f_solid_white",
        "f_solid_white_clean", "f_solid_yellow", "f_white", "f_white_clean", "f_yellow", "g_black", "g_blue",
        "g_default", "g_green", "g_orange", "g_pink", "g_purple", "g_solid_black", "g_solid_blue", "g_solid_default",
        "g_solid_green", "g_solid_orange", "g_solid_pink", "g_solid_purple", "g_solid_white", "g_solid_white_clean",
        "g_solid_yellow", "g_white", "g_white_clean", "g_yellow", "gate_1", "gate_1_neomilitary", "gate_1_purple",
        "gate_maelstrom", "shutter_w300_h250_default", "shutter_w300_h250_green", "shutter_w300_h250_green2",
        "shutter_w300_h250_grey", "shutter_w300_h250_military", "shutter_w300_h250_red", "shutter_w300_h250_yellow",
        "shutter_w600_h400", "shutter_w600_h400_green", "shutter_w600_h400_green2", "shutter_w600_h400_grey",
        "shutter_w600_h400_military", "shutter_w600_h400_red", "shutter_w600_h400_yellow"
    } },
    { [[base\gameplay\devices\doors\gates\appearances]], {
        "f_black_arasaka", "f_black_arasaka_solid", "f_black_arasaka_sq011_kerry", "f_blue", "f_blue_solid",
        "f_default", "f_default_solid", "f_green", "f_green_solid", "f_orange", "f_orange_solid", "f_pink",
        "f_pink_solid", "f_purple", "f_purple_solid", "f_white", "f_white_clean", "f_white_clean_solid",
        "f_white_solid", "f_yellow", "f_yellow_solid", "g_black_arasaka", "g_black_arasaka_solid", "g_blue",
        "g_blue_solid", "g_default", "g_default_solid", "g_green", "g_green_solid", "g_orange", "g_orange_solid",
        "g_pink", "g_pink_solid", "g_purple", "g_purple_solid", "g_white", "g_white_clean", "g_white_clean_solid",
        "g_white_solid", "g_yellow", "g_yellow_solid", "gate_entropy", "gate_neomilitary", "gate_purple",
        "w100_militarism_left", "w100_militarism_middle", "w100_militarism_right", "w150_default", "w150_green",
        "w150_green2", "w150_grey", "w150_h250_default", "w150_h250_green", "w150_h250_green2", "w150_h250_grey",
        "w150_h250_mall", "w150_h250_militarism", "w150_h250_military_v1", "w150_h250_red", "w150_h250_rusty",
        "w150_h250_yellow", "w150_militarism", "w150_military_v1", "w150_red", "w150_rusty", "w150_yellow",
        "w200_militarism", "w250_default", "w250_green", "w250_green2", "w250_grey", "w250_militarism",
        "w250_military_v1", "w250_red", "w250_rusty", "w250_yellow", "w300_default", "w300_green", "w300_green2",
        "w300_grey", "w300_h250_default", "w300_h250_green", "w300_h250_green2", "w300_h250_grey", "w300_h250_lizzies",
        "w300_h250_mall", "w300_h250_mall_metal", "w300_h250_militarism", "w300_h250_military_v1", "w300_h250_red",
        "w300_h250_yellow", "w300_militarism", "w300_military_v1", "w300_red", "w300_rusty", "w300_yellow",
        "w450_h250_mall", "w550_default", "w550_green", "w550_green2", "w550_grey", "w550_militarism",
        "w550_military_v1", "w550_red", "w550_rusty", "w550_yellow", "w600_h400_default", "w600_h400_green",
        "w600_h400_green2", "w600_h400_grey", "w600_h400_mall", "w600_h400_militarism", "w600_h400_military_v1",
        "w600_h400_red", "w600_h400_yellow", "w650_h250_mall", "w900_h250_mall", "w900_h600_default", "w900_h600_green",
        "w900_h600_green2", "w900_h600_grey", "w900_h600_kurt", "w900_h600_mall", "w900_h600_militarism",
        "w900_h600_military_v1", "w900_h600_red", "w900_h600_yellow"
    } },
    { [[base\gameplay\devices\doors\gates\base]], {
        "shutter_h150_base", "shutter_h250_base", "shutter_h400_base", "shutter_h600_base"
    } },
    { [[base\gameplay\devices\doors\gates]], {
        "corridor_gate", "fence_barred_large", "fence_barred_small", "gate_1", "gate_1_halfway_opened",
        "gate_1_ma_21_nid", "gate_maelstrom", "gate_metal_fence_1", "industrial_sliding_gate",
        "industrial_sliding_gate_megabuilding", "mall_shutter_w150_h250", "mall_shutter_w300_h250",
        "mall_shutter_w450_h250", "mall_shutter_w600_h400", "mall_shutter_w650_h250", "mall_shutter_w900_h250",
        "mall_shutter_w900_h600", "metal_sliding_gate_f", "metal_sliding_gate_g_door", "shutter_window_w100",
        "shutter_window_w150", "shutter_window_w150_h250", "shutter_window_w200", "shutter_window_w250",
        "shutter_window_w300", "shutter_window_w300_h250", "shutter_window_w550", "shutter_window_w600_h400",
        "shutter_window_w900_h600", "wire_fence_01_double", "wire_fence_02b_double", "wire_fence_02b_large",
        "wire_fence_02b_small", "wire_fence_swinging"
    } },
    { [[base\gameplay\devices\doors\single_door\appearances\decorative]], {
        "entropy_a", "entropy_a_frameless", "entropy_c", "entropy_c_baremetal", "entropy_c_baremetal_frameless",
        "entropy_c_baremetal_rusty", "entropy_h", "entropy_j", "entropy_j_v2", "entropy_k", "entropy_k_frosted",
        "entropy_k_lizzies", "glass", "glass_grey", "glass_steel", "glass_white", "hinged_a", "hinged_c", "hinged_d",
        "hinged_e", "hinged_e_frosted", "hinged_f", "hinged_g", "hinged_h", "kitsch_e", "kitsch_f", "kitsch_g",
        "kitsch_g_frameless", "kitsch_g_outerframe", "neokitsch_l", "neokitsch_m", "neomilitary_k",
        "neomilitary_k_frameless", "neomilitary_n", "neomilitary_n_dirty", "neomilitary_n_frameless",
        "neomilitary_n_marble", "neomilitary_n_v2"
    } },
    { [[base\gameplay\devices\doors\single_door\appearances]], {
        "entropy_a", "entropy_a_frameless", "entropy_a_mirror_fake", "entropy_a_mirror_real", "entropy_c",
        "entropy_c_102", "entropy_c_206", "entropy_c_bar", "entropy_c_baremetal", "entropy_c_baremetal_frameless",
        "entropy_c_baremetal_rusty", "entropy_h", "entropy_h_1237", "entropy_h_1238", "entropy_h_1241", "entropy_j",
        "entropy_j_v2", "entropy_k", "entropy_k_frosted", "entropy_k_v2", "glass", "glass_grey", "glass_steel",
        "glass_v", "glass_v_grey", "glass_v_steel", "glass_v_white", "glass_white", "hinged_a", "hinged_c", "hinged_d",
        "hinged_e", "hinged_e_frosted", "hinged_f", "hinged_g", "hinged_h", "kitsch_e", "kitsch_f", "kitsch_g",
        "kitsch_g_frameless", "kitsch_g_outerframe", "kitsch_g_outerframe_screen", "kitsch_h", "neokitsch_l",
        "neokitsch_m", "neomilitary_k", "neomilitary_k_frameless", "neomilitary_n", "neomilitary_n_dirty",
        "neomilitary_n_frameless", "neomilitary_n_marble", "neomilitary_n_v2", "q005_motel", "sq006_hidden",
        "trailerhouse", "v_secret_room"
    } },
    { [[base\gameplay\devices\doors\single_door\appearances\techie]], {
        "entropy_a", "entropy_c", "entropy_c_baremetal", "entropy_h", "entropy_j", "entropy_j_v2", "entropy_k",
        "entropy_k_v2", "kitsch_e", "kitsch_f", "kitsch_g", "neokitsch_l", "neokitsch_m", "neomilitary_k",
        "neomilitary_k_frameless", "neomilitary_n", "neomilitary_n_frameless", "neomilitary_n_v2"
    } },
    { [[base\gameplay\devices\doors\single_door]], {
        "glass_door_k", "glass_door_k_eng", "glass_door_k_frameless", "glass_door_k_v2", "glass_door_k_v2_eng",
        "glass_door_k_v3", "glass_door_k_v3_eng", "glass_single_door", "scavenger_door_a", "scavenger_door_b",
        "scavenger_door_c", "single_door_1", "single_door_1_baremetal", "single_door_1_baremetal_eng",
        "single_door_1_eng", "single_door_2", "single_door_2_eng", "single_door_3", "single_door_3_eng",
        "single_door_4", "single_door_4_eng", "single_door_5", "single_door_5_eng", "single_door_glass",
        "single_door_megabuilding", "single_door_megabuilding_eng", "single_door_scavengers",
        "single_door_scavengers_bathroom", "single_door_scavengers_c", "single_door_scavengers_eng",
        "single_door_v_secret_room", "single_hinged_door_1", "single_horizontal_sliding_door_1",
        "single_industrial_door_1", "single_sliding_door_1", "single_sliding_door_1_eng", "single_sliding_door_1_solo",
        "single_sliding_door_2_eng", "single_sliding_door_2a", "single_sliding_door_3", "single_sliding_door_3_eng",
        "single_sliding_door_4", "single_sliding_door_5", "single_sliding_door_5_eng", "single_sliding_door_5_noframe",
        "single_sliding_door_5_v2", "single_sliding_door_5_v2_eng", "single_vertical_sliding_door_1_",
        "tech_hinged_door", "trailerhouse_basic"
    } },
    { [[base\gameplay\devices\drop_points]], {
        "drop_point"
    } },
    { [[base\gameplay\devices\electrical_poles]], {
        "electrical_pole_a_dst", "electrical_pole_b_dst", "electrical_pole_c_dst", "electrical_pole_d_dst",
        "electrical_pole_e_dst", "electrical_pole_f_dst", "electrical_pole_g_dst", "electrical_pole_g_lamp_b_dst",
        "electrical_pole_g_lamp_b_lamp_variant_dst", "electrical_pole_g_lamp_c_dst",
        "electrical_pole_g_lamp_c_no_lamp_dst", "electrical_pole_g_lamp_d_dst", "electrical_pole_g_lamp_dst",
        "electrical_pole_g_lamp_e_dst", "electrical_pole_g_lamp_v2_dst", "electrical_pole_g_lamp_variant_dst",
        "electrical_pole_g_poor_dst"
    } },
    { [[base\gameplay\devices\elevators\appearances]], {
        "arasaka_1_door_speaker_advertising", "common_elevator_a_1_entrance",
        "common_elevator_a_1_entrance_devastated_q000", "common_elevator_a_1_entrance_dollhouse",
        "common_elevator_a_1_entrance_no_mechanism", "common_elevator_a_1_entrance_scavenger",
        "common_elevator_a_blue_1_entrance", "common_elevator_a_blue_1_entrance_hatch",
        "common_elevator_a_destroyed_maelstrom_1_entrance", "common_elevator_a_destroyed_tyger_claw_1_entrance",
        "common_elevator_a_intro_1_entrance", "common_elevator_a_sts_hey_rey_06",
        "common_elevator_a_valentinos_1_entrance", "common_elevator_a_valentinos_loc_dlc6_apart_hey_gle",
        "common_elevator_animations", "common_elevator_japan_town_tv", "common_elevator_occluders",
        "coomon_elevator_s_sts_hey_gle_05", "elevator_kitsch_a_1_entrance_3_open_walls",
        "elevator_kitsch_a_atlantis_1_entrance", "elevator_kitsch_a_atlantis_1_entrance_2_windows",
        "elevator_kitsch_a_hospital_1_entrance", "elevator_kitsch_a_jt_1_entrance",
        "elevator_kitsch_a_jt_1_entrance_2_windows", "elevator_kitsch_a_jt_1_entrance_2_windows_parade",
        "elevator_kitsch_a_jt_1_entrance_dollhouse", "elevator_kitsch_a_jt_1_entrance_parade",
        "elevator_kitsch_a_jt_1_entrance_tv", "elevator_neomilitary_a_1_door_sq017",
        "elevator_neomilitary_a_1_entrance_hatch", "elevator_neomilitary_a_1_entrance_v2",
        "elevator_neomilitary_a_2_entrances", "elevator_neomilitary_a_2_entrances_advertising",
        "elevator_neomilitary_a_arasaka_1_entrance", "elevator_neomilitary_a_arasaka_1_entrance_1_glass_wall",
        "elevator_neomilitary_a_arasaka_1_entrance_cables", "elevator_neomilitary_a_arasaka_1_entrance_speaker",
        "elevator_neomilitary_a_arasaka_1_entrance_switched2", "elevator_neomilitary_a_arasaka_level_70",
        "elevator_neomilitary_a_arasaka_saburo_office", "elevator_neomilitary_a_entropy_1_entrance",
        "elevator_neomilitary_a_fancy_restaurant", "elevator_neomilitary_a_hotel_1_entrance",
        "elevator_neomilitary_a_hotel_1_entrance_1_glass_wall", "elevator_neomilitary_a_hotel_1_ep1_expo",
        "elevator_neomilitary_a_hotel_1_ep1_expo_off", "elevator_neomilitary_a_hotel_2_entrances",
        "elevator_neomilitary_a_hotel_dirty", "elevator_neomilitary_a_hotel_konpeki_lockdown",
        "elevator_neomilitary_a_painting_dirty", "elevator_neomilitary_a_painting_dirty_q302_parkinglot",
        "elevator_neomilitary_sq017_nightclub", "kitsch_terminal", "neomilitary_terminal", "neomilitary_terminal_back",
        "terminal_entropy"
    } },
    { [[base\gameplay\devices\elevators\base]], {
        "lift_base"
    } },
    { [[base\gameplay\devices\elevators\common_elevator]], {
        "common_elevator_1", "common_elevator_fl_1", "common_lift"
    } },
    { [[base\gameplay\devices\elevators\construction_elevator]], {
        "construction_lift"
    } },
    { [[base\gameplay\devices\elevators\custom_tv]], {
        "elevator_tv_1"
    } },
    { [[base\gameplay\devices\elevators\industrial_elevator\appearances]], {
        "industrial_lift_alternate", "industrial_lift_default", "industrial_lift_tv"
    } },
    { [[base\gameplay\devices\elevators\industrial_elevator]], {
        "industrial_elevator_1", "industrial_elevator_2", "industrial_elevator_3_squat", "industrial_elevator_fl_1",
        "industrial_lift_1"
    } },
    { [[base\gameplay\devices\elevators\megabuilding_elevator]], {
        "combat_tower_lift_1", "ep1_akebono_elevator_temp", "megabuilding_elevator_1", "megabuilding_elevator_floor_1",
        "megabuilding_lift_1"
    } },
    { [[base\gameplay\devices\elevators\neomilitary_elevator]], {
        "neomilitary_lift"
    } },
    { [[base\gameplay\devices\elevators\platform_elevator]], {
        "platform_elevator", "platform_elevator_blockout", "platform_lift", "q305_bunker_elevator",
        "q305_bunker_elevator_broken"
    } },
    { [[base\gameplay\devices\elevators\terminals\appearances\entropy]], {
        "entropy_c"
    } },
    { [[base\gameplay\devices\elevators\terminals\appearances\int_electronics_001__device_neokitsch_c_elevator_outside]], {
        "int_electronics_001__device_neokitsch_c_elevator_outside_part"
    } },
    { [[base\gameplay\devices\elevators\terminals\appearances\int_electronics_001__device_neomilitary_c_elevator_outside]], {
        "int_electronics_001__device_neomilitary_c_elevator_outside_part", "neomilitary_terminal_fake_ui"
    } },
    { [[base\gameplay\devices\elevators\terminals\appearances\kitsch]], {
        "kitsch_c"
    } },
    { [[base\gameplay\devices\elevators\terminals]], {
        "elevator_floor_terminal_1", "elevator_floor_terminal_switch"
    } },
    { [[base\gameplay\devices\explosives]], {
        "antenna_base_explosive_arasaka", "antenna_base_explosive_ina_03", "boiler", "c4", "drug_production_station",
        "explosive_server", "explosive_tank_medium", "explosive_tank_small", "fire_extinguisher", "fuel_dispener",
        "fuel_dispener_b", "fuel_tank", "fuel_tank_extended_streaming_range", "furnace", "furnace_open", "gas_bottle",
        "gas_pipe_techie", "holo_sphere", "holo_sphere_lion", "laser_trip_mine", "laser_trip_mine_long",
        "laser_trip_mine_med", "laser_trip_mine_q003", "microwave", "microwave_b_neomilitarism", "mine_base",
        "mines_crate", "proximity_mine", "proximity_mine_lethal"
    } },
    { [[base\gameplay\devices\explosives\appearances\boiler]], {
        "b", "default", "friendly", "neomilitarism", "painted"
    } },
    { [[base\gameplay\devices\explosives\appearances\explosive_server]], {
        "explosive_server_arasaka_a", "explosive_server_arasaka_a_destroyed", "explosive_server_arasaka_b",
        "explosive_server_entropy", "explosive_server_entropy_base", "explosive_server_nemilitarism_small",
        "explosive_server_nemilitarism_small_destroyed", "explosvie_server_neomilitarism",
        "explosvie_server_neomilitarism_destroyed"
    } },
    { [[base\gameplay\devices\explosives\appearances\fuel_tank]], {
        "fuel_tank_burned_a", "fuel_tank_burned_b", "fuel_tank_default"
    } },
    { [[base\gameplay\devices\explosives\appearances\microwave]], {
        "entorpism", "kitch", "neomilitarism"
    } },
    { [[base\gameplay\devices\explosives\base]], {
        "explosive_base", "holo_sphere_base"
    } },
    { [[base\gameplay\devices\fact_invoker\appearances]], {
        "old_phone_fact_invoker"
    } },
    { [[base\gameplay\devices\fact_invoker]], {
        "fact_invoker"
    } },
    { [[base\gameplay\devices\fast_travel\appearences]], {
        "data_terminal_b_kitsch", "data_terminal_b_kitsch_clean", "data_terminal_b_kitsch_clean_small_holo",
        "data_terminal_b_kitsch_small_holo", "data_terminal_c_neomilitary", "data_terminal_c_neomilitary_clean",
        "data_terminal_c_neomilitary_clean_small_holo", "data_terminal_c_neomilitary_small_holo",
        "data_terminal_e_entropy", "data_terminal_e_entropy_clean", "data_terminal_e_entropy_clean_small_holo",
        "data_terminal_e_entropy_clean_small_holo_apart_hey_gle", "data_terminal_e_entropy_small_holo",
        "data_terminal_e_entropy_small_holo__apart_wat_nid", "fast_travel_gate_holo_a", "fast_travel_gate_holo_b",
        "fast_travel_gate_holo_new_narrow"
    } },
    { [[base\gameplay\devices\fast_travel]], {
        "data_term_1", "data_term_2", "data_term_3", "fast_travel_gate_1"
    } },
    { [[base\gameplay\devices\forklift\appearences]], {
        "forklift_a", "forklift_b", "forklift_c", "forklift_d", "forklift_e", "forklift_f", "scissors_lift_a"
    } },
    { [[base\gameplay\devices\forklift]], {
        "forklift", "scissors_lift"
    } },
    { [[base\gameplay\devices\frames\base\appearances]], {
        "smart_frame_ac", "smart_frame_ad", "smart_frame_af"
    } },
    { [[base\gameplay\devices\frames\base]], {
        "frame_base", "smart_frame_a", "smart_frame_ab", "smart_frame_ac", "smart_frame_ac_small", "smart_frame_ad",
        "smart_frame_ae", "smart_frame_af", "smart_frame_af_big", "smart_frame_af_watson"
    } },
    { [[base\gameplay\devices\hatch\appearances]], {
        "grate_entropy", "grate_neomilitary", "hatch_basic", "hatch_entropy", "hatch_neomilitary"
    } },
    { [[base\gameplay\devices\hatch]], {
        "grate_neomilitary_hinged", "grate_neomilitary_horizontal", "grate_neomilitary_vertical", "hatch",
        "hatch_horizontal_grate_hinged", "hatch_horizontal_grate_sliding_horizontal",
        "hatch_horizontal_grate_sliding_vertical", "hatch_horizontal_vent_hinged",
        "hatch_horizontal_vent_sliding_horizontal", "hatch_horizontal_vent_sliding_vertical",
        "hatch_horizontal_vent_sliding_vertical_quickhack", "hatch_neomilitary_hinged", "hatch_neomilitary_horizontal",
        "hatch_neomilitary_vertical", "hatch_sewer_pipe"
    } },
    { [[base\gameplay\devices\holograms]], {
        "casino_chip_a", "casino_chip_stack_high_a", "casino_chip_stack_low_a", "casino_chip_stack_mid_a",
        "droid_heavy_a", "holo_device", "holo_stripper", "holographic_full_dimension_projector"
    } },
    { [[base\gameplay\devices\home_appliances\animated_decorations]], {
        "holo_decoration_1"
    } },
    { [[base\gameplay\devices\home_appliances\candles]], {
        "candle_device"
    } },
    { [[base\gameplay\devices\home_appliances\fans]], {
        "air_conditioning_1", "ceiling_fan_1", "ceiling_fan_2", "ceiling_fan_off", "factory_fan_2",
        "wind_turbine_badlands_a", "wind_turbine_badlands_b", "wind_turbine_badlands_b_small"
    } },
    { [[base\gameplay\devices\home_appliances\holo_feeder]], {
        "holo_feeder_1", "holo_feeder_spinning", "holo_feeder_spinning_reverse", "holo_feeder_spinning_small"
    } },
    { [[base\gameplay\devices\home_appliances\holo_table]], {
        "conference_holo_table", "holo_table_base"
    } },
    { [[base\gameplay\devices\home_appliances\movable_wall_screen]], {
        "movable_wall_screen"
    } },
    { [[base\gameplay\devices\home_appliances\radio_sets\appearances]], {
        "array_a", "array_b", "elevator_neomilitary", "radio_entropy", "radio_kitsch", "radio_neomilitary",
        "radio_wall_neokitsch", "radio_wall_neokitsch_vertical", "set_a_big", "set_a_small", "single_a",
        "single_a_gold"
    } },
    { [[base\gameplay\devices\home_appliances\radio_sets]], {
        "radio_1", "radio_kitsch_1", "radio_neomilitary_1", "sound_system", "speaker", "speaker_virtual"
    } },
    { [[base\gameplay\devices\home_appliances\toilet\appearances]], {
        "kitsch", "kitsch_blue", "kitsch_lime", "kitsch_pink", "poor", "poor_square", "rich", "rich_neomilitary"
    } },
    { [[base\gameplay\devices\home_appliances\toilet]], {
        "toilet"
    } },
    { [[base\gameplay\devices\home_appliances\tv_sets\appearances]], {
        "arasaka_monitor_a", "television_entropy_16x9", "television_entropy_21x9", "television_kitsch_16x9",
        "television_kitsch_21x9", "television_kitsch_21x9_big", "television_neokitsch_16x9",
        "television_neokitsch_21x9", "television_neokitsch_brass_16x9", "television_neokitsch_brass_21x9",
        "television_neokitsch_brass_21x9_big", "television_neokitsch_wood_16x9", "television_neokitsch_wood_21x9",
        "television_neokitsch_wood_21x9_big", "television_neomilitary_16x9", "television_neomilitary_small_16x9",
        "television_tablet_entropy_16x9", "television_tablet_kitsch_16x9", "television_tablet_neo_kitsch_16x9",
        "television_tablet_neo_military_16x9", "television_wardrobe_b_16x9", "television_wardrobe_c_16x9",
        "tv_appearence_1", "tv_appearence_10", "tv_appearence_11", "tv_appearence_12", "tv_appearence_2",
        "tv_appearence_3", "tv_appearence_4", "tv_appearence_5", "tv_appearence_6", "tv_appearence_7",
        "tv_appearence_8", "tv_appearence_9"
    } },
    { [[base\gameplay\devices\home_appliances\tv_sets]], {
        "screen_1", "tv_1", "tv_2", "tv_3", "tv_4", "tv_5", "tv_6", "tv_device_base", "tv_medical_monitor",
        "wall_screen_1"
    } },
    { [[base\gameplay\devices\home_appliances\window_blinders]], {
        "industrial_shutters", "industrial_shutters_big", "industrial_shutters_broken", "window_blinders"
    } },
    { [[base\gameplay\devices\home_appliances\windows\appearances]], {
        "rooftop_dark", "rooftop_light"
    } },
    { [[base\gameplay\devices\home_appliances\windows\destructible]], {
        "garage_glass_aa", "window_lab_aa", "window_lab_ab", "window_lab_ac"
    } },
    { [[base\gameplay\devices\home_appliances\windows]], {
        "int_jp_apartment_a_wall_window_mid_h400_l300_b", "iron_grid", "roof_top_window_1", "roof_top_window_2",
        "roof_top_window_3", "rooftop_industrial_skylight_1", "window_base"
    } },
    { [[base\gameplay\devices\home_appliances\windows_one_sided\appearances]], {
        "glass_destro", "glass_standard"
    } },
    { [[base\gameplay\devices\home_appliances\windows_one_sided]], {
        "display_glass", "display_glass_atrium", "konpeki_hotel_glass", "wallscreen_huge"
    } },
    { [[base\gameplay\devices\intercom\appearances]], {
        "entropy", "kitsch", "neokitsch", "neomilitary"
    } },
    { [[base\gameplay\devices\intercom]], {
        "intercom_entropy", "intercom_kitsch", "intercom_neokitsch", "intercom_neomilitary"
    } },
    { [[base\gameplay\devices\ladder\appearances]], {
        "10m_gen_default", "10m_gen_metal", "10m_gen_military", "11m_gen_default", "11m_gen_metal", "11m_gen_military",
        "12m_gen_default", "12m_gen_metal", "12m_gen_military", "2m_gen_default", "2m_gen_metal", "2m_gen_military",
        "360cm_gen_default", "360cm_gen_metal", "360cm_gen_military", "3m_gen_default", "3m_gen_metal",
        "3m_gen_military", "4m_gen_default", "4m_gen_metal", "4m_gen_military", "5m_gen_default", "5m_gen_metal",
        "5m_gen_military", "6m_gen_default", "6m_gen_metal", "6m_gen_military", "7m_gen_default", "7m_gen_metal",
        "7m_gen_military", "8m_gen_default", "8m_gen_metal", "8m_gen_military", "9m_gen_default",
        "9m_gen_default_short", "9m_gen_metal", "9m_gen_metal_short", "9m_gen_military", "9m_gen_military_short"
    } },
    { [[base\gameplay\devices\ladder]], {
        "ladder_10m", "ladder_11m", "ladder_12m", "ladder_2m", "ladder_3.60m", "ladder_3m", "ladder_4m",
        "ladder_4m_sliding", "ladder_5m", "ladder_6m", "ladder_7m", "ladder_8m", "ladder_9m"
    } },
    { [[base\gameplay\devices\lcd_screens\appearences]], {
        "hangout_commercials_arc_600", "hangout_commercials_arc_700", "hangout_commercials_long",
        "hangout_commercials_short", "hangout_diode_arc_600", "hangout_diode_arc_700", "hangout_diode_long",
        "hangout_diode_short", "hangout_pavement_diode_screen", "hangout_pavement_screen", "holo_screen_a",
        "holo_screen_a_w1000_h150", "holo_screen_a_w100_h15", "holo_screen_a_w100_h300", "holo_screen_a_w1500_h150",
        "holo_screen_a_w150_h15", "holo_screen_a_w200_h15", "holo_screen_a_w200_h45", "holo_screen_a_w25_h15",
        "holo_screen_a_w340_h15", "holo_screen_a_w500_h150", "holo_screen_a_w50_h15", "holo_screen_a_w8500_h1275",
        "monitor_21x9", "monitor_21x9_black", "screen_a", "screen_a_w1000_h150", "screen_a_w100_h15",
        "screen_a_w1500_h150", "screen_a_w150_h15", "screen_a_w300_h15", "screen_a_w500_h15", "screen_a_w500_h150",
        "screen_a_w500_h30", "screen_a_w50_h15", "screen_a_w50_h30", "screen_a_w600_h20", "screen_a_w8500_h1275"
    } },
    { [[base\gameplay\devices\lcd_screens]], {
        "hangout_1", "lcd_screen_1"
    } },
    { [[base\gameplay\devices\lighting\advertising\billboard_frame]], {
        "billboard_frame_a", "billboard_frame_a_screen_a", "billboard_frame_b", "billboard_frame_d",
        "billboard_frame_d_screen_a", "billboard_frame_e", "billboard_frame_f", "billboard_frame_g"
    } },
    { [[base\gameplay\devices\lighting\advertising\signage\neon_japanese_text]], {
        "neon_24_open_arrow_front", "neon_24_open_arrow_side", "neon_hotel_vacant_pods_front",
        "neon_hotel_vacant_pods_side_big", "neon_tengu_tattoos_side"
    } },
    { [[base\gameplay\devices\lighting]], {
        "electric_light_base"
    } },
    { [[base\gameplay\devices\lighting\gameplay]], {
        "airdrop_light_pole", "alarm_light", "ceiling_generic", "ceiling_netrunner", "floating_dogtown_reflector",
        "floating_dogtown_reflector_gi", "floor_generic", "floor_netrunner", "metro_lights", "metro_lights_a",
        "q115_jungle_light", "q115_planter_container", "reflector_base", "standing_reflector", "standing_reflector_a",
        "standing_reflector_b", "standing_reflector_c", "standing_reflector_c_chimera_tank",
        "standing_reflector_c_chimera_tank_balcony", "standing_reflector_d", "standing_reflector_ep1_sts_03"
    } },
    { [[base\gameplay\devices\lighting\gameplay\appearances]], {
        "ceiling_hanging_megabuilding", "ceiling_hanging_sts_3", "ceiling_long_dollhouse", "ceiling_square",
        "corridor_i", "dogtown_45h_reflector", "dogtown_reflector_floating", "floor_entropy_e", "jungle_long",
        "jungle_round", "reflector_a", "reflector_a_we_ep1_01", "reflector_b", "reflector_b_q306",
        "reflector_b_q306_cold", "reflector_b_spaceexpo", "reflector_b_spaceexpo_yellow", "reflector_c",
        "reflector_c_chimera_tamk", "reflector_c_chimera_tank_balcony", "reflector_c_spaceexpo",
        "reflector_c_spaceexpo_yellow", "reflector_c_sts_03_lc2", "reflector_c_sts_03_lc3", "reflector_c_sts_03_lc5",
        "reflector_c_sts_03_lc8", "reflector_c_sts_03_lc8_shadows", "reflector_c_sts_03_lc_7",
        "reflector_c_sts_03_manequins", "reflector_d", "reflector_d_spaceexpo", "reflector_d_spaceexpo_yellow",
        "reflector_floating", "sts_12_reflector_a_long_streaming"
    } },
    { [[base\gameplay\devices\lighting\industrial\entropy_ceiling_bar_lamp]], {
        "entropy_ceiling_bar_lamp_a_3m", "entropy_ceiling_bar_lamp_a_4m"
    } },
    { [[base\gameplay\devices\lighting\industrial\entropy_lamp]], {
        "entropy_lamp_e"
    } },
    { [[base\gameplay\devices\lighting\industrial\entropy_office_lamp]], {
        "entropy_office_lamp_a_ceiling", "entropy_office_lamp_a_wall"
    } },
    { [[base\gameplay\devices\lighting\industrial\industrial_ceiling_light_01]], {
        "industrial_ceiling_light_01_arroyo_6thstreet", "industrial_ceiling_light_01_arroyo_orange",
        "industrial_ceiling_light_01_d_lamp", "industrial_ceiling_light_01_e_lamp",
        "industrial_ceiling_light_01_f_lamp", "industrial_ceiling_light_01_h_lamp",
        "industrial_ceiling_light_01_i_lamp", "industrial_ceiling_light_01_j_lamp",
        "industrial_ceiling_light_01_northside_maelstrom_lamp", "industrial_ceiling_light_01_northside_red",
        "industrial_ceiling_light_01_northside_tiger_claw", "industrial_ceiling_lights_01_northside_maelstrom_lamp_b",
        "industrial_ceiling_lights_01_northside_tiger_claw_b", "industrial_ceiling_lights_01_northside_tiger_claw_c"
    } },
    { [[base\gameplay\devices\lighting\industrial\spotlight]], {
        "nc_prison_spotlight_a", "spotlight_a", "spotlight_a_bright", "spotlight_a_rundown_apartment",
        "spotlight_arroyo_ground", "spotlight_b", "spotlight_b_wall", "spotlight_b_wall_seismic_area", "spotlight_c",
        "spotlight_d_lamp_a", "spotlight_d_lamp_a_cccp_small_plants", "spotlight_d_lamp_a_glen_overhang",
        "spotlight_maelstrom", "spotlight_northside_ma_27", "spotlight_northside_ma_27_b", "sts_13"
    } },
    { [[base\gameplay\devices\lighting\lab\surgery_lamp_large]], {
        "surgery_lamp_large_a", "surgery_lamp_large_b"
    } },
    { [[base\gameplay\devices\lighting\public_utility\electrical\electrical_pole]], {
        "elecrical_pole_g_lamp_ranchocoronado_orange", "electical_pole_g_lamp_c", "electrical_pole_g_lamp",
        "electrical_pole_g_lamp_a", "electrical_pole_g_lamp_a_kabuki", "electrical_pole_g_lamp_elcoyote_flicker",
        "electrical_pole_g_lamp_favelas", "electrical_pole_g_lamp_ghosttown", "electrical_pole_g_lamp_glen",
        "electrical_pole_g_lamp_inlandavenue", "electrical_pole_g_lamp_inlandavenue_orange",
        "electrical_pole_g_lamp_kabuki", "electrical_pole_g_lamp_kabuki_lightchannel",
        "electrical_pole_g_lamp_lch_blue", "electrical_pole_g_lamp_northside", "electrical_pole_g_lamp_northside_cold",
        "electrical_pole_g_lamp_northside_cyan", "electrical_pole_g_lamp_northside_greenish",
        "electrical_pole_g_lamp_northside_orange", "electrical_pole_g_lamp_northside_red",
        "electrical_pole_g_lamp_northside_reddish", "electrical_pole_g_lamp_northside_yellow",
        "electrical_pole_g_lamp_rancho_off", "electrical_pole_g_lamp_ranchocoronoado_greenish",
        "electrical_pole_g_lamp_ranchocoronoado_orange"
    } },
    { [[base\gameplay\devices\lighting\residential\ceiling_lamp]], {
        "ceiling_lamp_long_a", "ceiling_lamp_long_a_dollhouse", "ceiling_lamp_long_a_squat",
        "ceiling_lamp_rectangle_wide_inside_a", "ceiling_lamp_square_a"
    } },
    { [[base\gameplay\devices\lighting\residential\corpo_lamp_desk]], {
        "corpo_lamp_desk_a", "corpo_lamp_desk_b"
    } },
    { [[base\gameplay\devices\lighting\residential\corridor_light]], {
        "corridor_light_a", "corridor_light_a_love_shack", "corridor_light_b", "corridor_light_b_sts",
        "corridor_light_c", "corridor_light_c_love_shack", "corridor_light_c_seismic_area", "corridor_light_c_sts",
        "corridor_light_d_love_shack", "corridor_light_g", "corridor_light_g_bd_studio",
        "corridor_light_g_q104_powerplant", "corridor_light_g_sts", "corridor_light_g_v2", "totentanz_light_flicker"
    } },
    { [[base\gameplay\devices\lighting\street\street_lamps]], {
        "street_lamp_a", "street_lamp_a_ca_off", "street_lamp_a_cz", "street_lamp_a_spaceport",
        "street_lamp_a_spaceport_rooftop", "street_lamp_a_terracognita", "street_lamp_arasaka_ceiling_v2_cold",
        "street_lamp_arasaka_g_cold", "street_lamp_arasaka_g_greenish", "street_lamp_arasaka_h_small_cold",
        "street_lamp_arasaka_j_tall_blue", "street_lamp_arasaka_wall_cold", "street_lamp_arasakanorthside_long_warm",
        "street_lamp_arroyo_y_orange", "street_lamp_arroyo_y_orange_2", "street_lamp_c_highway_side_v1",
        "street_lamp_cccpz_b", "street_lamp_cccpz_c", "street_lamp_ceiling_hw_red", "street_lamp_ceiling_hw_warm_v2",
        "street_lamp_e", "street_lamp_f", "street_lamp_f_rancho", "street_lamp_g_cc_charter_hill_master",
        "street_lamp_g_hw_double_rancho_cold", "street_lamp_g_jt", "street_lamp_g_jt_double", "street_lamp_g_no",
        "street_lamp_g_north_oak_dim", "street_lamp_g_short_radius", "street_lamp_g_tg_1", "street_lamp_h_pacifica",
        "street_lamp_highway_a_arasaka_blue_cc", "street_lamp_highway_northside", "street_lamp_j_spaceport",
        "street_lamp_j_tall_a_v1", "street_lamp_j_tall_a_v1_jt_off", "street_lamp_j_tall_a_v1_north_oak",
        "street_lamp_long_northside_ma_16", "street_lamp_long_northside_ma_22", "street_lamp_north_oak_highway",
        "street_lamp_northside_b_double_cold_cargotrain", "street_lamp_northside_biotechnica",
        "street_lamp_northside_c_small_cold", "street_lamp_northside_cold",
        "street_lamp_northside_greenish_wall_inside_short", "street_lamp_northside_h_small_cold",
        "street_lamp_northside_h_small_warm", "street_lamp_northside_i_cold", "street_lamp_northside_red_wall_short",
        "street_lamp_northside_tall_cold", "street_lamp_northside_wall_k_cold", "street_lamp_northside_wall_red",
        "street_lamp_pacifica_cz_single", "street_lamp_tall_northside", "street_lamp_tunnel_northoak",
        "street_lamps_northside_tanks_warm"
    } },
    { [[base\gameplay\devices\lights\destructible]], {
        "ceiling_lamp_long_dst", "ceiling_lamp_long_phx", "corridor_light_a", "corridor_light_b", "corridor_light_jt",
        "industrial_ceiling_light_01_d_lamp", "industrial_ceiling_light_01_e_dst", "industrial_ceiling_light_01_e_lamp",
        "industrial_ceiling_light_01_f_lamp", "industrial_ceiling_light_01_j_dst", "industrial_ceiling_light_01_j_lamp",
        "standing_reflector_c"
    } },
    { [[base\gameplay\devices\lights\indestructible]], {
        "arasaka_waterfront_double_neon", "arasaka_waterfront_lamp_e", "arroyo_corridor_light_c45",
        "arroyo_corridor_light_f", "arroyo_corridor_light_f_big", "arroyo_double_neon", "arroyo_fluorescent_lamp_b",
        "arroyo_spotlight_small_warm", "arroyo_tech_light_tank", "arroyo_tech_lights_catwalk", "arroyo_tech_pipes",
        "arroyo_tech_pipes_small", "arroyo_tech_pipes_v2", "arroyo_tech_pipes_v2_warm", "arroyo_tech_pipes_warm",
        "arroyo_tech_pipes_warm_dim", "arroyo_wall_lamp", "arroyo_wall_lamp_a", "arroyo_wall_lamp_c",
        "arroyo_wall_lamp_narrow", "arroyo_wall_lamp_narrow_streetgi", "arroyo_wall_spotlight", "bulb_a_v2",
        "bulb_long_dim", "bulb_long_squad", "bulb_short_squad", "bulb_short_yellow",
        "ceiling_lamp_rectangle_wide_inside_a", "ceiling_light_circular_a", "cha_wall_lamp_d",
        "combat_tower_double_neon", "corridor_light_b", "corridor_light_b_small", "corridor_light_b_small_red_mesh",
        "corridor_light_b_small_shadow", "corridor_light_b_sts_hey_gle_05", "corridor_light_c", "corridor_light_c_45",
        "corridor_light_c_lch_tunnel", "corridor_light_c_lch_tunnel_top", "corridor_light_c_lch_tunnel_top_double",
        "corridor_light_c_off", "corridor_light_d", "corridor_light_d_love_shack", "corridor_light_e",
        "corridor_light_e_lch_green", "corridor_light_h", "corridor_light_i", "corridor_light_i_small",
        "entropy_lamp_b", "entropy_office_lamp_a_wall", "entropy_office_lamp_wall_we05", "favelas_bulb_a",
        "favelas_fluorescent_lamp", "favelas_fluorescent_lamp_a", "favelas_wal_lamp_a", "favelas_wall_lamp_a_tech",
        "favelas_wall_lamp_c", "favelas_wall_spotlight", "fluorescent_lamp_a", "fluorescent_lamp_b",
        "gas_station_a_lamp", "gle_wall_lamp_a_cyan", "gle_wall_lamp_a_technical_red",
        "gle_wall_lamp_a_technical_yellow", "gle_wall_lamp_a_windows", "gle_wall_lamp_c_cyan", "gle_wall_lamp_c_yellow",
        "gle_wall_lamp_d_narrow_cyan", "hanging_lamp_a", "industrial_ceiling_light_01_d_small",
        "industrial_ceiling_light_01_f_small", "industrial_ceiling_light_01_f_small_complex",
        "jpn_ceiling_light_circular_a_blue", "jpn_corridor_light_d", "jpn_corridor_light_e",
        "jpn_corridor_light_f_entropy_green", "jpn_spotlight_b_wall_entropy_cyan", "jpn_spotlight_small",
        "jpn_wall_lamp_a_technical_blue", "jpn_wall_lamp_a_technical_red", "jpn_wall_lamp_c",
        "jpn_wall_lamp_c_entropy_orange", "jpn_wall_lamp_d", "jpn_wall_lamp_d_narrow", "jpn_wall_spotlight",
        "jt_ceiling_lamp_cage_b", "jt_corridor_light_b", "jt_corridor_light_c", "jt_corridor_light_c_v2",
        "jt_corridor_light_i", "jt_wall_lamp_a", "jt_wall_lamp_a_cage", "jt_wall_lamp_a_technical_industrialyellow",
        "kab_ceiling_spot_yellow", "kab_corridor_light_e_green", "kab_corridor_light_e_yellow",
        "kab_corridor_light_i_small_yellow", "kab_corridor_light_i_yellow", "kab_spotlight_b_wall_green",
        "kab_spotlight_b_wall_highway", "kab_spotlight_b_wall_yellow", "kab_wall_lamp_a_technical_yellow",
        "kab_wall_lamp_c_floor", "kab_wall_lamp_c_yellow", "kab_wall_lamp_d_narrow_yellow", "kab_wall_lamp_d_yellow",
        "lch_ceiling_light_circular_a_green", "lch_corridor_light_b_yellow", "lch_corridor_light_d",
        "lch_corridor_light_d_wide", "lch_corridor_light_f", "lch_fluorescent_lamp_a_blue",
        "lch_fluorescent_lamp_a_green", "lch_fluorescent_lamp_a_orange", "lch_fluorescent_lamp_b",
        "lch_fluorescent_lamp_b_blue", "lch_fluorescent_lamp_b_yellow", "lch_hanging_lamp_a", "lch_neon_a_blue",
        "lch_neon_a_redstreet", "lch_spotlight_b_wall_bright", "lch_spotlight_b_wall_green",
        "lch_spotlight_b_wall_orange", "lch_spotlight_b_wall_yellow", "lch_wall_lamp_a_cage",
        "lch_wall_lamp_a_cage_ep1", "lch_wall_lamp_a_technical_orange", "lch_wall_lamp_c_01", "lch_wall_lamp_c_02",
        "lch_wall_lamp_c_cyan", "lch_wall_lamp_c_floor", "lch_wall_lamp_c_green", "lch_wall_lamp_c_orange",
        "lch_wall_lamp_c_yellow", "lch_wall_lamp_d", "lch_wall_lamp_d_narrow", "lch_wall_lamp_d_narrow_yellow",
        "lch_wall_lamp_market", "nc_prison_wall_lamp", "neon_light_a", "neon_light_a_orange",
        "northoak_corridor_light_small", "northoak_spotlight_", "northoak_tech_light", "northoak_wall_lamp_narrow",
        "northside_chimney_corridor_light_b", "northside_corridor_b_light_small", "northside_corridor_light_c_45",
        "northside_corridor_light_c_45_small", "northside_double_neon", "northside_double_neon_hanging",
        "northside_entropy_lamp_e", "northside_entropy_lamp_e_dim", "northside_entropy_lamp_e_tech_light",
        "northside_fluorescent_lamp_a", "northside_ground_spotlight", "northside_hanging_single_neon",
        "northside_industrial_ceiling", "northside_neon_sphub", "northside_shop_light_d", "northside_single_neon",
        "northside_single_neon_dim", "northside_street_lamp_narrow_docks", "northside_wall_lamp_a",
        "northside_wall_lamp_a_cage", "northside_wall_lamp_a_technical_red", "northside_wall_lamp_a_v2",
        "northside_wall_lamp_arrow_cranes", "northside_wall_lamp_narrow", "pac_bulb", "pac_bulb_short",
        "pac_fluorescent_lamp_b", "pac_spotlight_b_wall", "pac_wall_lamp_a_technical", "pac_wall_lamp_d_narrow",
        "rancho_bulb_a", "rancho_corridor_light_b_small", "rancho_corridor_light_c45", "rancho_corridor_light_c45_b",
        "rancho_corridor_light_c45_small", "rancho_corridor_light_f", "rancho_cranes_spotlight",
        "rancho_dam_corridor_light_c_45", "rancho_dam_corridor_light_c_45_double", "rancho_entropy_ceiling_lamp_a",
        "rancho_entropy_ceiling_lamp_b", "rancho_entropy_ceiling_lamp_d", "rancho_entropy_office_lamp_a",
        "rancho_entropy_street_lamp_a", "rancho_entropy_wall_lamp_a", "rancho_flat_lamp_a", "rancho_fluorescent_lamp",
        "rancho_gas_station_a_lamp", "rancho_hanging_fixture_a_smal_horizontal",
        "rancho_hanging_fixture_a_smal_horizontal_big", "rancho_hanging_fixture_a_small", "rancho_haning_wall_lamp_a",
        "rancho_neon_light_a", "rancho_neon_light_b", "rancho_wall_lamp_a_cage", "rancho_wall_lamp_a_narrow",
        "rancho_wall_lamp_a_small", "rancho_wall_lamp_a_small_double", "rancho_wall_lamp_a_tech_blue",
        "rancho_wall_lamp_a_tech_red", "rancho_wall_lamp_c", "rancho_wall_lamp_c_single_cage",
        "rancho_wall_lamp_c_warm", "rancho_wall_lamp_ceiling_a", "rancho_wall_spotlight", "spaceport_rooftop_spot",
        "spotlight_b_wall", "spotlight_c", "spotlight_c_glen", "spotlight_c_glen_v2", "takemura_hideout_wall_lamp",
        "vdr_wall_lamp_a_cage", "wall_lamp_a", "wall_lamp_a_red_mesh", "wall_lamp_a_technical_red", "wall_lamp_b",
        "wall_lamp_c", "wall_lamp_ceiling_a", "wall_lamp_ceiling_b", "wall_lamp_d", "wall_lamp_d_narrow"
    } },
    { [[base\gameplay\devices\lights\indestructible\ceiling_lamps]], {
        "corridor_light_c_hospital", "corridor_light_c_mealstrom", "corridor_light_c_mealstrom_channel_five",
        "corridor_light_c_mealstrom_channel_six", "corridor_light_c_mealstrom_flicker",
        "corridor_light_c_mealstrom_green", "corridor_light_c_mealstrom_yellow", "corridor_light_d_hospital"
    } },
    { [[base\gameplay\devices\lights\invulnerable]], {
        "ambient_light_nomesh"
    } },
    { [[base\gameplay\devices\masters\access_points]], {
        "accesspoint", "accesspoint_crouch", "accesspoint_hidden", "antenna_access_point", "antenna_access_point_small",
        "corpse_access_point", "network_area", "router_wall", "router_wall_stillage", "virtual_accesspoint"
    } },
    { [[base\gameplay\devices\masters\access_points\appearences]], {
        "access_point_socket_a_entropy", "access_point_socket_b_entropy", "access_point_socket_c_kitsch",
        "access_point_socket_d_kitsch", "access_point_socket_e_neomil", "access_point_socket_f_neomil",
        "access_point_socket_g_neokitsch", "access_point_socket_h_neokitsch", "antenna_small",
        "antenna_small_access_point_entropy_a", "antenna_small_access_point_neomilitary_b", "arasaka_access_point_b",
        "router_b", "router_entropy", "socket_base"
    } },
    { [[base\gameplay\devices\masters\actions_sequencer]], {
        "actions_sequencer"
    } },
    { [[base\gameplay\devices\masters\alarm_security]], {
        "alarm", "alarm_kitsch", "alarm_neokitsch", "alarm_neomilitary"
    } },
    { [[base\gameplay\devices\masters\alarm_security\appearances]], {
        "entropy", "kitsch", "neokitsch", "neomilitary"
    } },
    { [[base\gameplay\devices\masters\computers\appearances]], {
        "computer_appearance_1", "computer_appearance_1_angle_15", "computer_appearance_1_angle_20",
        "computer_appearance_1_angle_25", "computer_appearance_2", "computer_appearance_2_angle_15",
        "computer_appearance_2_angle_20", "computer_appearance_2_angle_25", "computer_appearance_3",
        "computer_appearance_3_angle_15", "computer_appearance_3_angle_20", "computer_appearance_3_angle_25",
        "computer_appearance_4", "computer_appearance_4_angle_15", "computer_appearance_4_angle_20",
        "computer_appearance_4_angle_25", "laptop_appearance_1", "laptop_appearance_2", "laptop_appearance_3",
        "laptop_appearance_kitsch", "laptop_appearance_kitsch_q105_dollhouse", "laptop_appearance_neo_kitsch",
        "laptop_appearance_neo_kitsch_fingers", "laptop_appearance_neo_kitsch_medical", "laptop_appearance_q201"
    } },
    { [[base\gameplay\devices\masters\computers]], {
        "computer_1", "computer_2", "computer_3", "computer_4", "computer_device_base", "computer_movable", "laptop_1"
    } },
    { [[base\gameplay\devices\masters\control_panels\appearences]], {
        "arasaka_control_panel", "control_panel_appearance_1", "control_panel_appearance_2",
        "control_panel_appearance_3"
    } },
    { [[base\gameplay\devices\masters\control_panels]], {
        "control_panel_1", "control_panel_device_base", "control_panel_station"
    } },
    { [[base\gameplay\devices\masters\electric_box\appearances]], {
        "entropy", "kitsch", "neokitsch", "neomilitary"
    } },
    { [[base\gameplay\devices\masters\electric_box]], {
        "electric_box"
    } },
    { [[base\gameplay\devices\masters\fuse_box\appearences]], {
        "power_generator", "stand_generator"
    } },
    { [[base\gameplay\devices\masters\fuse_box]], {
        "fuse", "fusebox", "generator"
    } },
    { [[base\gameplay\devices\masters\loot_container_access_point]], {
        "loot_container_access_point", "loot_container_access_point_airdrop"
    } },
    { [[base\gameplay\devices\masters\smart_house]], {
        "smart_house_controller_1", "smart_window_1", "smart_window_2", "smart_window_small"
    } },
    { [[base\gameplay\devices\masters\switches\appearances]], {
        "entropy", "kitsch", "neokitsch", "neomilitary", "simple"
    } },
    { [[base\gameplay\devices\masters\switches]], {
        "button_1", "switch_1", "switch_entropy", "switch_kitsch", "switch_neokitsch", "switch_neomilitary",
        "switch_virtual"
    } },
    { [[base\gameplay\devices\masters\terminals\appearances]], {
        "entropy_collider", "kitsch", "neokitsch", "neomilitary", "simple_terminal_appearance_1",
        "terminal_appearance_1", "terminal_appearance_2", "terminal_appearance_3", "terminal_appearance_4",
        "transparent"
    } },
    { [[base\gameplay\devices\masters\terminals]], {
        "door_terminal_1", "door_terminal_1b", "door_terminal_1c", "door_terminal_2", "elevator_terminal_1",
        "simple_terminal", "terminal", "terminal_2", "terminal_3", "terminal_device_base"
    } },
    { [[base\gameplay\devices\mirrors]], {
        "smart_mirror", "smart_mirror_afterlife", "smart_mirror_afterlife_nix", "smart_mirror_curved_right",
        "smart_mirror_curved_right_vertical", "smart_mirror_judys_apartment", "smart_mirror_left_bd",
        "smart_mirror_left_dollhouse", "smart_mirror_lizzies", "smart_mirror_middle_konpeki",
        "smart_mirror_middle_small", "smart_mirror_mirror_a_shorter", "smart_mirror_mr_hands_room",
        "smart_mirror_nomad_camp", "smart_mirror_notell_bathroom", "smart_mirror_peralez_penthouse",
        "smart_mirror_poor_bathroom", "smart_mirror_q101_corridor", "smart_mirror_right_reversed",
        "smart_mirror_right_riot", "smart_mirror_right_sunset", "smart_mirror_v_penthouse", "smart_mirror_vertical"
    } },
    { [[base\gameplay\devices\movable\appearances]], {
        "movable_dumpster_base_appearance", "movable_dumpster_with_lids"
    } },
    { [[base\gameplay\devices\movable]], {
        "movable_device_base", "movable_device_dumpster", "movable_device_rack"
    } },
    { [[base\gameplay\devices\movable\movable_rack]], {
        "movable_rack_industrial_shelf_i", "movable_rack_rich_asian_wardrobe_01_b"
    } },
    { [[base\gameplay\devices\network]], {
        "door_system", "personnel_system", "surveillance_system"
    } },
    { [[base\gameplay\devices\occluders]], {
        "stillage_industrial"
    } },
    { [[base\gameplay\devices\open_path\appearences]], {
        "weak_fence_a"
    } },
    { [[base\gameplay\devices\open_path]], {
        "weak_fence"
    } },
    { [[base\gameplay\devices\portals\appearences]], {
        "portal_4x8m", "portal_single_door_no_frame", "portal_single_door_with_frame"
    } },
    { [[base\gameplay\devices\portals]], {
        "portal_1"
    } },
    { [[base\gameplay\devices\security_systems\detectors\appearances]], {
        "door_detector_big_no_frame", "door_detector_small_no_frame", "door_detector_small_with_frame"
    } },
    { [[base\gameplay\devices\security_systems\detectors]], {
        "detector_base", "door_detector", "door_detector_small", "security_laser"
    } },
    { [[base\gameplay\devices\security_systems\security_area]], {
        "security_area_1"
    } },
    { [[base\gameplay\devices\security_systems\security_gate_and_locker]], {
        "security_gate", "security_gate_lock", "weapon_locker"
    } },
    { [[base\gameplay\devices\security_systems]], {
        "security_system"
    } },
    { [[base\gameplay\devices\security_systems\security_turret\appearances\ceiling]], {
        "ceiling_arasaka", "ceiling_maxtac", "ceiling_militech", "security_turret_ceiling_1"
    } },
    { [[base\gameplay\devices\security_systems\security_turret\appearances]], {
        "default_security_turret_1", "kurt_security_turret_1"
    } },
    { [[base\gameplay\devices\security_systems\security_turret]], {
        "ceiling_turret", "security_turret_1", "security_turret_1_nav", "security_turret_2"
    } },
    { [[base\gameplay\devices\security_systems\security_turret\special]], {
        "arasaka_ceo_floor_turret", "arasaka_nest_ceiling_turret", "big_turret_1", "portable_vehicle_rocketlauncher",
        "security_turret_ceiling_prevention", "turret_car_attach", "turret_valgus_attach", "vehicle_turret"
    } },
    { [[base\gameplay\devices\security_systems\surveillance_cameras\appearances]], {
        "camera_old", "ceiling_camera_1", "ceiling_camera_1_militech", "ceiling_civilian", "ceiling_militech",
        "security_surveillance_camera_old", "surveillance_camera_1", "surveillance_camera_1_militech", "wall_civilian",
        "wall_militech"
    } },
    { [[base\gameplay\devices\security_systems\surveillance_cameras]], {
        "surveillance_camera"
    } },
    { [[base\gameplay\devices\smoke_machine]], {
        "smoke_machine"
    } },
    { [[base\gameplay\devices\stash\appearances]], {
        "kerry_villa", "nomad_camps", "river_trailer_park_stash", "v_room"
    } },
    { [[base\gameplay\devices\stash]], {
        "invisiblescenestash", "stash"
    } },
    { [[base\gameplay\devices\street_signs\hangouts\appearances]], {
        "hangout_commercials_arc_600", "hangout_commercials_arc_700", "hangout_commercials_long",
        "hangout_commercials_short", "hangout_diode_arc_600", "hangout_diode_arc_700", "hangout_diode_long",
        "hangout_diode_short", "hangout_pavement_diode_screen", "hangout_pavement_screen"
    } },
    { [[base\gameplay\devices\street_signs\hangouts]], {
        "hangout_1"
    } },
    { [[base\gameplay\devices\street_signs\lcd_screens\appearences]], {
        "holo_screen_a", "holo_screen_a_w1000_h150", "holo_screen_a_w100_h15", "holo_screen_a_w100_h300",
        "holo_screen_a_w1500_h150", "holo_screen_a_w150_h15", "holo_screen_a_w160_h30", "holo_screen_a_w200_h15",
        "holo_screen_a_w200_h45", "holo_screen_a_w340_h15", "holo_screen_a_w500_h150", "holo_screen_a_w50_h15",
        "holo_screen_a_w8500_h1275", "screen_a", "screen_a_w1000_h150", "screen_a_w100_h15", "screen_a_w1500_h150",
        "screen_a_w150_h15", "screen_a_w300_h15", "screen_a_w500_h15", "screen_a_w500_h150", "screen_a_w500_h30",
        "screen_a_w50_h15", "screen_a_w50_h30", "screen_a_w600_h20", "screen_a_w8500_h1275"
    } },
    { [[base\gameplay\devices\street_signs\lcd_screens]], {
        "lcd_screen_1", "room_number_1"
    } },
    { [[base\gameplay\devices\street_signs\metro_signs]], {
        "metro_sign_a_3_3x1", "metro_sign_b_3_3x1", "metro_sign_c_3_3x1", "metro_sign_d_3_3x1"
    } },
    { [[base\gameplay\devices\street_signs\race_checkpoint]], {
        "race_checkpoint", "race_checkpoint_left", "race_checkpoint_right"
    } },
    { [[base\gameplay\devices\street_signs\road_signs]], {
        "highway_sign_a_3_5x1", "highway_sign_a_3_5x1_v2", "highway_sign_a_3_5x1_v3", "highway_sign_a_3_5x1_v4",
        "highway_sign_a_3_5x1_v5", "highway_sign_a_3_5x1_v6", "highway_sign_aa", "highway_sign_ab", "highway_sign_ac",
        "highway_sign_ba", "highway_sign_bb", "highway_sign_bc", "highway_sign_bd", "highway_sign_be",
        "highway_sign_bf", "highway_sign_ca", "highway_sign_cb", "highway_sign_da", "highway_sign_db",
        "highway_sign_db_median_double_twolanes", "highway_sign_db_median_double_twolanes_one_side", "highway_sign_dc",
        "highway_sign_dd", "highway_sign_ea", "highway_sign_eb", "highway_sign_ec", "highway_sign_ed",
        "highway_sign_ee", "highway_sign_ef", "road_sign_a_1x1", "road_sign_a_1x1_big", "road_sign_a_1x1_double",
        "road_sign_a_1x2", "road_sign_b_1x1", "road_sign_b_1x1_double", "road_sign_b_1x2", "road_sign_c_1x1",
        "road_sign_c_1x1_double", "road_sign_c_1x2", "road_sign_d_1x1", "road_sign_d_1x1_big", "road_sign_d_1x2",
        "road_sign_dynamic", "road_sign_e_1x1", "road_sign_f_1x1", "road_sign_g_1x1"
    } },
    { [[base\gameplay\devices\street_signs\street_signs]], {
        "street_sign_a_3_3x1", "street_sign_b_3_3x1", "street_sign_c_3_3x1", "street_sign_d_3_6x2",
        "street_sign_e_3_6x2", "street_sign_f_3_6x1", "street_sign_f_3_6x1_big", "street_sign_g_3_5x1",
        "street_sign_h_16x9_ad", "street_sign_k_3_3x1_ad"
    } },
    { [[base\gameplay\devices\systems\security_system]], {
        "security_area", "security_system"
    } },
    { [[base\gameplay\devices\traffic\crossing_lights]], {
        "crossing_light_1"
    } },
    { [[base\gameplay\devices\traffic\destruction]], {
        "destructible_pole", "lamp_a_northside_meatfactory_dim_master", "lamp_a_northside_meatfactory_master",
        "lamp_d_little_china_master", "lamp_d_northside_reddish_master", "lamp_d_northside_warm_master",
        "lamp_d_vdr_master", "lamp_e_long", "lamp_e_short", "lamp_f_arroyo_static"
    } },
    { [[base\gameplay\devices\traffic]], {
        "intersectionmanager"
    } },
    { [[base\gameplay\devices\traffic\lights]], {
        "car_lights_a"
    } },
    { [[base\gameplay\devices\traffic\managers]], {
        "intersection_manager", "lane_manager"
    } },
    { [[base\gameplay\devices\traffic\ncart_timetables]], {
        "ncart_timetable_1", "ncart_timetable_2"
    } },
    { [[base\gameplay\devices\traffic\road_blockade\appearances]], {
        "neomilitary", "neomilitary_nostand", "neomilitary_nostand_small", "neomilitary_small", "poor", "poor_nostand",
        "poor_nostand_small", "poor_small", "road_block_arasaka_default", "road_block_arasaka_metal_a",
        "road_block_arasaka_rust_a", "road_block_arasaka_short_default", "road_block_arasaka_short_rust",
        "road_block_araska_short_metal", "road_block_entropy", "road_block_neomilitary"
    } },
    { [[base\gameplay\devices\traffic\road_blockade]], {
        "road_barrier_neomilitary", "road_barrier_neomilitary_small", "road_barrier_poor", "road_barrier_poor_small",
        "road_block", "road_block_arasaka", "road_block_arasaka_short", "road_block_area"
    } },
    { [[base\gameplay\devices\traffic\traffic_lights\appearances]], {
        "a_default", "a_red", "a_yellow", "b_default", "b_red", "b_yellow", "c_default", "c_red", "c_yellow",
        "f_default", "f_red", "f_yellow", "g_default", "g_red", "g_yellow"
    } },
    { [[base\gameplay\devices\traffic\traffic_lights]], {
        "traffic_light_1", "traffic_light_2"
    } },
    { [[base\gameplay\devices\traffic\zebras\appearances]], {
        "10m", "10m_padded", "1460cm", "15m", "20m", "2260cm", "2460cm", "2460cm_full", "30m", "3460cm", "35m", "5m"
    } },
    { [[base\gameplay\devices\traffic\zebras]], {
        "zebra", "zebra_1", "zebra_3"
    } },
    { [[base\gameplay\devices\utilities\gym_accessories]], {
        "chest_press_machine", "punching_bag"
    } },
    { [[base\gameplay\devices\utilities\industrial]], {
        "industrial_cleaning_machine"
    } },
    { [[base\gameplay\devices\utilities\jukebox\appearances]], {
        "default", "v1", "v2"
    } },
    { [[base\gameplay\devices\utilities\jukebox]], {
        "jukebox"
    } },
    { [[base\gameplay\devices\utilities\netrunner\appearances]], {
        "v2020", "voodoo_a", "voodoo_a_v2", "voodoo_b", "voodoo_c", "voodoo_d", "voodoo_e", "voodoo_f"
    } },
    { [[base\gameplay\devices\utilities\netrunner]], {
        "braindance_headset", "netrunner_chair"
    } },
    { [[base\gameplay\devices\utilities\perks]], {
        "coreperkpowerup", "perkpowerup"
    } },
    { [[base\gameplay\devices\vending_machines\appearances]], {
        "ice_machine_blue", "ice_machine_elegance", "ice_machine_orange", "ice_machine_small_a", "ice_machine_small_b",
        "vending_machine_a_brendan", "vending_machine_a_burrito", "vending_machine_a_burrito_2m",
        "vending_machine_a_burrito_3m", "vending_machine_a_burrito_gi_off", "vending_machine_a_burrito_q003",
        "vending_machine_a_mrwhitey", "vending_machine_a_orgiatic", "vending_machine_a_shwab",
        "vending_machine_a_slaughterhouse", "vending_machine_a_slaughterhouse_ep1", "vending_machine_b_burrito",
        "vending_machine_b_burrito_cage", "vending_machine_b_cirrus", "vending_machine_b_cirrus_cage",
        "vending_machine_b_holobites", "vending_machine_b_holobites_cage", "vending_machine_b_holobites_sts_hey_rey_01",
        "vending_machine_b_leelou", "vending_machine_b_leelou_cage", "vending_machine_b_shwab",
        "vending_machine_b_shwab_cage", "vending_machine_b_slaughterhouse", "vending_machine_b_slaughterhouse_cage",
        "vending_machine_b_sojasil", "vending_machine_b_sojasil_cage", "vending_machine_c_chromanticore",
        "vending_machine_c_cirrus", "vending_machine_c_nicola", "vending_machine_c_tiancha",
        "vending_machine_d_chromanticore", "vending_machine_d_chromanticore_stadium",
        "vending_machine_d_chromanticore_sts_hey_rey_01", "vending_machine_d_cirrus", "vending_machine_d_moonchies",
        "vending_machine_d_moonchies_2m", "vending_machine_d_moonchies_no_light", "vending_machine_d_nicola",
        "vending_machine_d_slaughterhouse", "vending_machine_d_sojasil", "vending_machine_d_sojasil_voodooboy_den",
        "vending_machine_e_chromanticore", "vending_machine_e_cirrus", "vending_machine_e_moonchies",
        "vending_machine_e_mrwhitey", "vending_machine_e_nicola", "vending_machine_e_slaughterhouse",
        "vending_machine_f_burrito", "vending_machine_f_burrito_sts_hey_rey_01", "vending_machine_f_holobites",
        "vending_machine_f_leelou", "vending_machine_f_mrwhitey", "vending_machine_f_orgiatic",
        "vending_machine_f_shwab", "vending_machine_f_sojasil", "vending_machine_i_burrito",
        "vending_machine_i_burrito_sts_hey_rey_01", "vending_machine_i_holobites", "vending_machine_i_leelou",
        "vending_machine_i_leelou_2", "vending_machine_i_moonchies", "vending_machine_i_mrwhitey",
        "vending_machine_i_orgiatic", "vending_machine_i_shwab", "vending_machine_i_sojasil", "vending_machine_j",
        "vending_machine_k_chromanticore", "vending_machine_k_cirrus", "vending_machine_k_nicola",
        "vending_machine_k_run_down", "vending_machine_k_tiancha", "vending_machine_k_voodooboy_den",
        "vending_machine_o_chromanticore", "vending_machine_o_chromanticore_dollhouse", "vending_machine_o_cirrus",
        "vending_machine_o_moonchies", "vending_machine_o_moonchies_dollhouse", "vending_machine_o_nicola",
        "vending_machine_o_nicola_dollhouse", "vending_machine_o_nicola_sts_hey_gle_04",
        "vending_machine_o_nicola_sts_hey_rey_01", "vending_machine_o_nicola_voodooboy_den",
        "vending_machine_o_tiancha", "vending_machine_v_apartment"
    } },
    { [[base\gameplay\devices\vending_machines]], {
        "ice_machine", "vending_machine_1", "vending_machine_2", "vending_machine_3", "vending_machine_base",
        "vending_machine_v", "vending_machine_weapons_1", "vending_terminal_1"
    } },
    { [[base\gameplay\devices\ventilation_system\activators]], {
        "activator_base", "activator_hackable", "activator_netrunner_console", "activator_techie_console_1",
        "activator_techie_panel", "spiderbot_activator", "spiderbot_activator_sprinklers",
        "ventilation_activator_maintenance_panel", "ventilation_activator_shootable",
        "ventilation_activator_shootable_wire", "ventilation_activator_valve", "ventilation_activator_vent"
    } },
    { [[base\gameplay\devices\ventilation_system\activators\custom]], {
        "ventilation_activator_truck"
    } },
    { [[base\gameplay\devices\ventilation_system\areas]], {
        "ventilation_area"
    } },
    { [[base\gameplay\devices\ventilation_system\effectors]], {
        "effector_gas", "effector_particle", "effector_smoke", "effector_steam", "effector_steam_pipe",
        "effector_ventilation_grate", "effector_ventilation_netrunner_nest"
    } },
    { [[base\gameplay\devices\wardrobe\appearances]], {
        "apart_cct_dtn", "apart_hey_gle", "apart_v", "apart_wat_nid", "apart_wbr_jpn", "default", "invisible"
    } },
    { [[base\gameplay\devices\wardrobe]], {
        "wardrobe"
    } },
    { [[base\gameplay\devices\window_display]], {
        "window_display_pills", "window_display_pills_v2"
    } },
    { [[base\gameplay\items]], {
        "ammo_drop_entity", "generic_ammo_drop", "generic_big_item_drop", "generic_item_drop", "generic_item_include",
        "generic_loot_drop", "generic_small_item_drop", "generic_throwable_item_drop", "grenade_entity",
        "ice_cube_drop", "multitool_entity"
    } },
    { [[base\gameplay\items\consumables\alcohol\appearances]], {
        "abydos_classic", "abydos_classic_censored", "abydos_king_size", "abydos_king_size_censored", "bolshevik_vodka",
        "broseph", "bumelant", "calavera_feliz", "centzon_totochtin", "champaradise", "chateau_piquette", "donaghys",
        "generic_alcohol", "joe_tiel_okie_hooch", "oduggan"
    } },
    { [[base\gameplay\items\consumables\alcohol]], {
        "base_alcohol_item"
    } },
    { [[base\gameplay\items\consumables]], {
        "base_consumable", "base_drink_item", "base_food_item", "injector"
    } },
    { [[base\gameplay\items\consumables\drinks\appearances]], {
        "black_coffee", "cactus_juice", "chromanticore", "cirrus_cola_classic", "cirrus_cola_light", "cirrus_cola_lime",
        "coffee_with_milk", "coffee_with_milk_and_sugar", "dairing_diary_milkshake", "deutsche_kola", "duchonator",
        "filtered_rainwater", "generic_bottle", "generic_cup", "kale_ale", "loot_bag_drink", "matapang_coffee",
        "matapang_decaf", "naranjita_classic", "naranjita_zero", "nicola", "nicola_red", "nicola_silver",
        "nicola_white", "real_water_sparkling", "real_water_still", "sain_ruisseau", "soop", "soulhiker",
        "spunky_monkey", "spunky_monkey_mint", "te_matcha", "te_oolong", "te_sencha", "tiancha", "tiancha_kumkwat",
        "tiancha_pomegranate", "tiancha_pomelo", "tomato_juice", "vatnajokull_sparkling", "vatnajokull_still",
        "vita_mine", "water"
    } },
    { [[base\gameplay\items\consumables\drinks]], {
        "base_drink_item"
    } },
    { [[base\gameplay\items\consumables\food\appearances]], {
        "all_foods_meat_delight", "all_foods_veggie_delight", "artichoke_and_avocado_flavor_pizza", "burrito_xxl",
        "burrito_xxl_pink", "burrito_xxl_turquoise", "cat_food", "chinese_food", "dark_chocccolate", "dried_meat",
        "eezy_beef", "energy_bars", "generic_food", "gojilla", "got_escargot", "hail_saitan", "hawt_dawg",
        "holobites_grape_pie", "holobites_mint_pie", "holobites_peach_pie", "jambalaya", "leelou_beans_lagoon",
        "leelou_beans_meyer_lemon", "leelou_beans_plaintain", "leelou_beans_tropical", "locust_peperoni_pizza",
        "loot_bag_food", "milk_chocccolate", "moonchies", "moonchies_andromeda", "moonchies_pulsar",
        "moonchies_sour_planet", "mr_whitey", "mr_whitey_cristal", "mr_whitey_spice", "onigiri_salmon",
        "onigiri_wakame", "orgiatic", "orgiatic_salsa_agave", "orgiatic_vinegar_chilli", "pierres_croissants",
        "pop_turd", "rammmmen", "shwabshwab_blue", "shwabshwab_grape", "shwabshwab_ketchup", "slaughterhouse_jerky",
        "slaughterhouse_kielbasa", "slaughterhouse_vegetarian", "soiasil_machistadog", "sojasil_eruption",
        "sojasil_molotov_coctail", "sojasil_nitroglycerin", "sojasil_radioactive", "sojasil_second_impact", "soy_paste",
        "synth_snack", "taco", "tajine", "tamales", "tofu_tuna_and_pineapple_pizza", "yikes_tofu_bar"
    } },
    { [[base\gameplay\items\consumables\food]], {
        "base_food_item"
    } },
    { [[base\gameplay\items\consumables\inhalers\appearances]], {
        "drug_inhaler_1", "drug_inhaler_2", "drug_inhaler_3", "drug_inhaler_4", "drug_inhaler_5", "drug_inhaler_6"
    } },
    { [[base\gameplay\items\consumables\inhalers]], {
        "base_inhaler_item"
    } },
    { [[base\gameplay\items\consumables\injectors\appearances]], {
        "injector_1"
    } },
    { [[base\gameplay\items\consumables\injectors]], {
        "base_injector_item"
    } },
    { [[base\gameplay\items\consumables\skillbooks\appearances]], {
        "generic_skillbook"
    } },
    { [[base\gameplay\items\consumables\skillbooks]], {
        "base_skillbook_item"
    } },
    { [[base\gameplay\items\equipment\face]], {
        "player_face_item"
    } },
    { [[base\gameplay\items\equipment\feet]], {
        "player_feet_item"
    } },
    { [[base\gameplay\items\equipment]], {
        "generic_cyberware_dummy"
    } },
    { [[base\gameplay\items\equipment\hat]], {
        "player_head_item"
    } },
    { [[base\gameplay\items\equipment\legs]], {
        "player_legs_item"
    } },
    { [[base\gameplay\items\equipment\outfit]], {
        "player_outfit_item"
    } },
    { [[base\gameplay\items\equipment\torso]], {
        "player_inner_torso_item", "player_outer_torso_item"
    } },
    { [[base\gameplay\items\equipment\underwear]], {
        "player_underwear_bottom_item", "player_underwear_item", "player_underwear_top_item"
    } },
    { [[base\gameplay\items\misc\appearances]], {
        "abstract_painting", "antistress_ball_junk", "ashtray_junk", "broken_poker_chip_junk", "calumet_junk",
        "candle_junk", "champagne_bucket_junk", "chaplet_a_junk", "chaplet_b_junk", "cheese_knife",
        "cigarette_pack_a_junk", "cigarette_pack_b_junk", "decanter", "destroyed_bag", "destroyed_bag2",
        "destroyed_can", "destroyed_can_blue", "destroyed_can_flat", "destroyed_can_flat_blue", "disinfectant_junk",
        "exxxpress", "flare_junk", "gag", "glowstick_junk", "guitar_pick_junk", "hair_wax_junk", "hand_fan_a_junk",
        "hand_fan_b_junk", "higienic_bag", "incense_junk", "kashmir", "lighter_junk", "lottery_sheet_junk",
        "luv_compartment", "medical_gaze_junk", "medicine_bottle", "nda_junk", "old_food_can_junk",
        "paint_spray_a_junk", "paint_spray_b_junk", "perfume_bottle_a_junk", "perfume_bottle_b_junk", "pilomancer",
        "playing_cards_a_junk", "playing_cards_b_junk", "protector", "q005_iguana_egg_junk",
        "q204_yeheyuan_cigarettes_junk", "shred_clothes", "stapler_junk", "studded_dildo", "surgical_scissors_junk",
        "surgical_tongs_junk", "syringe_junk", "toy_cube_junk", "vinyl_a_junk", "vinyl_a_record_junk",
        "voodoo_bowl_junk"
    } },
    { [[base\gameplay\items\misc]], {
        "base_book_case_item", "base_junk_item", "base_money_item", "base_vending_machine_junk", "ice_cube"
    } },
    { [[base\gameplay\loot\containers\ammo_cases]], {
        "ammo_case_small"
    } },
    { [[base\gameplay\loot\containers\ammo_cases\appearances]], {
        "ammo_case_entropic_a", "ammo_case_small_neomilitary_a", "ammo_case_small_placeholder"
    } },
    { [[base\gameplay\loot\containers\bodies\appearances]], {
        "lying_body_placeholder"
    } },
    { [[base\gameplay\loot\containers\bodies]], {
        "generic_body_container_include", "lying_body", "ma_corpse_container", "mb_corpse_container",
        "mba_corpse_container", "mf_corpse_container", "wa_corpse_container", "wba_corpse_container"
    } },
    { [[base\gameplay\loot\containers\chemicals_chests\appearances]], {
        "chemicals_chest_medium", "chemicals_chest_medium_entropic_a", "chemicals_chest_medium_neomilitary_a"
    } },
    { [[base\gameplay\loot\containers\chemicals_chests]], {
        "chemicals_chest_medium"
    } },
    { [[base\gameplay\loot\containers\common_freezers\appearances]], {
        "common_freezer_small_entropy_a", "common_freezer_small_neomilitary_a", "common_freezer_small_placeholder"
    } },
    { [[base\gameplay\loot\containers\common_freezers]], {
        "common_freezer_small"
    } },
    { [[base\gameplay\loot\containers\common_suitcases\appearances]], {
        "common_suitcase_small_default", "common_suitcase_small_kitsch_a", "common_suitcase_small_neomilitary_a",
        "suitcase_small_placeholder"
    } },
    { [[base\gameplay\loot\containers\common_suitcases]], {
        "common_suitcase_small"
    } },
    { [[base\gameplay\loot\containers\consumables_kits\appearances]], {
        "consumables_kit_small_entropy_a", "consumables_kit_small_neomilitary_a", "consumables_kit_small_placeholder"
    } },
    { [[base\gameplay\loot\containers\consumables_kits]], {
        "consumable_kit_small"
    } },
    { [[base\gameplay\loot\containers\crates\appearances]], {
        "crate_small_entropy_a", "crate_small_neomilitary_a", "crate_small_placeholder"
    } },
    { [[base\gameplay\loot\containers\crates]], {
        "crate_small"
    } },
    { [[base\gameplay\loot\containers\cupboards\appearances]], {
        "cupboard_small_entropy"
    } },
    { [[base\gameplay\loot\containers\cupboards]], {
        "cupboard_small"
    } },
    { [[base\gameplay\loot\containers\equipment_cases\appearances]], {
        "equipment_case_medium_entropy_a", "equipment_case_medium_neomilitary_a", "equipment_case_medium_placeholder",
        "equipment_case_small_entropy_a", "equipment_case_small_neomilitary_a", "equipment_case_small_placeholder"
    } },
    { [[base\gameplay\loot\containers\equipment_cases]], {
        "equipment_case_medium", "equipment_case_small"
    } },
    { [[base\gameplay\loot\containers\first_aid_kits\appearances]], {
        "first_aid_kit_small", "first_aid_kit_small_bloody"
    } },
    { [[base\gameplay\loot\containers\first_aid_kits]], {
        "first_aid_kit_small"
    } },
    { [[base\gameplay\loot\containers\gadgets_cases\appearances]], {
        "gadgets_case_small_neomilitary_a", "gadgets_case_small_placeholder"
    } },
    { [[base\gameplay\loot\containers\gadgets_cases]], {
        "gadgets_case_small"
    } },
    { [[base\gameplay\loot\containers]], {
        "generic_container_include"
    } },
    { [[base\gameplay\loot\containers\lockers\appearances]], {
        "locker_medium_entropy", "locker_medium_kitsch_a", "locker_medium_neokitsch", "locker_medium_neomilitary",
        "locker_medium_placeholder"
    } },
    { [[base\gameplay\loot\containers\lockers]], {
        "locker_medium"
    } },
    { [[base\gameplay\loot\containers\ow_containers\appearances\backpack]], {
        "backpack_a"
    } },
    { [[base\gameplay\loot\containers\ow_containers\appearances\bag]], {
        "bag_b"
    } },
    { [[base\gameplay\loot\containers\ow_containers\appearances\broken_drone]], {
        "broken_drone"
    } },
    { [[base\gameplay\loot\containers\ow_containers\appearances\document_file]], {
        "document_file_a"
    } },
    { [[base\gameplay\loot\containers\ow_containers\appearances\laptop_bag]], {
        "laptop_bag_a"
    } },
    { [[base\gameplay\loot\containers\ow_containers]], {
        "backpack", "bag", "broken_drone", "document_file", "laptop_bag"
    } },
    { [[base\gameplay\loot\containers\ripperdoc_freezers\appearances]], {
        "medium_ripperdoc_freezer_entropic_a", "medium_ripperdoc_freezer_entropic_a_off",
        "medium_ripperdoc_freezer_neomilitary_a", "medium_ripperdoc_freezer_placeholder"
    } },
    { [[base\gameplay\loot\containers\ripperdoc_freezers]], {
        "medium_ripperdoc_freezer"
    } },
    { [[base\gameplay\loot\containers\safes\appearances]], {
        "safe_medium_black_entropy_a", "safe_medium_entropy_a", "safe_medium_placeholder"
    } },
    { [[base\gameplay\loot\containers\safes]], {
        "safe_medium"
    } },
    { [[base\gameplay\loot\containers\toolboxes\appearances]], {
        "toolbox_medium_placeholder", "toolbox_small_entropy_a", "toolbox_small_neomilitary_a"
    } },
    { [[base\gameplay\loot\containers\toolboxes]], {
        "medium_toolbox"
    } },
    { [[base\gameplay\loot\containers\valuable_crates\appearances]], {
        "valuable_crate_neokitsch_a", "valuable_crate_neomilitary_a", "valuable_crate_small_placeholder"
    } },
    { [[base\gameplay\loot\containers\valuable_crates]], {
        "valuable_crate_small"
    } },
    { [[base\gameplay\loot\containers\weapon_cases\appearances]], {
        "weapon_case_medium_entropy_a", "weapon_case_medium_neomilitary_a", "weapon_case_small_entropy",
        "weapon_case_small_neomilitary_a", "weapon_case_small_placeholder"
    } },
    { [[base\gameplay\loot\containers\weapon_cases]], {
        "weapon_case_medium", "weapon_case_small"
    } },
    { [[base\gameplay\loot\containers\weapon_lockers\appearances]], {
        "weapon_locker_medium_entropy_a", "weapon_locker_medium_neomilitary_a", "weapon_locker_medium_placeholder"
    } },
    { [[base\gameplay\loot\containers\weapon_lockers]], {
        "weapon_locker_medium"
    } },
    { [[base\gameplay\loot\decorative_containers\cabinets\appearances]], {
        "industrial_cabinet_medium_b", "kitchen_diner_set_a_cabinet_a", "kitchen_diner_set_a_cabinet_b",
        "kitchen_diner_set_a_cabinet_c", "lab_cabinet_big_01_a", "lab_cabinet_big_01_c", "lab_cabinet_big_01_e",
        "lab_cabinet_medium_a", "poor_kitchen_cabinet_medium_g"
    } },
    { [[base\gameplay\loot\decorative_containers\cabinets]], {
        "cabinet_big", "cabinet_medium"
    } },
    { [[base\gameplay\loot\decorative_containers\carts\appearances]], {
        "medical_cart_medium_a"
    } },
    { [[base\gameplay\loot\decorative_containers\carts]], {
        "cart_medium"
    } },
    { [[base\gameplay\loot\decorative_containers\cases\appearances]], {
        "military_case_medium_a", "military_case_medium_c", "military_case_medium_d", "military_case_medium_e",
        "military_case_medium_i"
    } },
    { [[base\gameplay\loot\decorative_containers\cases]], {
        "case_medium"
    } },
    { [[base\gameplay\loot\decorative_containers\desks\appearances]], {
        "industrial_desk_medium_c", "industrial_desk_medium_d"
    } },
    { [[base\gameplay\loot\decorative_containers\desks]], {
        "desk_medium"
    } },
    { [[base\gameplay\loot\decorative_containers\machines\appearances]], {
        "factory_machine_medium_c"
    } },
    { [[base\gameplay\loot\decorative_containers\machines]], {
        "machine_medium"
    } },
    { [[base\gameplay\loot\decorative_containers\refrigerators\appearances]], {
        "poor_refrigerator_medium_a", "poor_refrigerator_medium_a_off"
    } },
    { [[base\gameplay\loot\decorative_containers\refrigerators]], {
        "refrigerator_medium"
    } },
    { [[base\gameplay\loot\decorative_containers\shelves\appearances]], {
        "industrial_shelf_big_a", "industrial_shelf_big_b"
    } },
    { [[base\gameplay\loot\decorative_containers\shelves]], {
        "shelf_big"
    } },
    { [[base\gameplay\loot\decorative_containers\stands\appearances]], {
        "poor_market_stand_small_a", "poor_market_stand_small_c"
    } },
    { [[base\gameplay\loot\decorative_containers\stands]], {
        "market_stand_small"
    } },
    { [[base\gameplay\loot\decorative_containers\tables\appearances]], {
        "lab_table_big_a"
    } },
    { [[base\gameplay\loot\decorative_containers\tables]], {
        "table_big"
    } },
    { [[base\gameplay\loot\decorative_containers\toolboxes\appearances]], {
        "toolbox_small_a", "toolbox_small_b", "toolbox_small_c", "toolbox_small_d", "toolbox_small_f",
        "toolbox_small_g"
    } },
    { [[base\gameplay\loot\decorative_containers\toolboxes]], {
        "toolbox_small"
    } },
    { [[base\gameplay\loot\decorative_containers\weapon_racks\appearances]], {
        "wilsons_shop_weapon_rack_a"
    } },
    { [[base\gameplay\loot\decorative_containers\weapon_racks]], {
        "weapon_rack_medium"
    } },
    { [[base\gameplay\loot\loot_bags]], {
        "base_drop_bag", "base_player_drop_bag"
    } },
    { [[base\gameplay\loot\loot_bags\corpo]], {
        "arasaka_drop_bag", "kang_tao_drop_bag", "militech_drop_bag", "ncpd_drop_bag", "trauma_team_drop_bag"
    } },
    { [[base\gameplay\loot\loot_bags\gang]], {
        "adelcaldos_drop_bag", "animals_drop_bag", "maelstrom_drop_bag", "moxies_drop_bag", "scavengers_drop_bag",
        "sixth_street_drop_bag", "tyger_claws_drop_bag", "valentinos_drop_bag", "voodoo_boys_drop_bag",
        "wraiths_drop_bag"
    } },
    { [[base\gameplay\loot\shard_cases\appearances]], {
        "shard_case_container_entropy", "shard_case_container_kitsch", "shard_case_container_neokitsch",
        "shard_case_container_neomilitary", "shard_case_perk_points"
    } },
    { [[base\gameplay\loot\shard_cases]], {
        "shard_case_container"
    } },
    { [[base\gameplay\loot\simulated_containers\briefcase\appearances]], {
        "simulated_briefcase_kitsch"
    } },
    { [[base\gameplay\loot\simulated_containers\briefcase]], {
        "simulated_briefcase"
    } },
    { [[base\gameplay\loot\tokens\consumables]], {
        "airhypo_token", "consumable_token", "drink_token", "drug_token", "food_token", "inhaler_token",
        "injector_token", "large_food_token", "medium_food_token", "small_food_token"
    } },
    { [[base\gameplay\loot\tokens\consumables\alcohol]], {
        "any_alcohol_token", "good_quality_alcohol", "low_quality_alcohol", "medium_quality_alcohol",
        "top_quality_alcohol"
    } },
    { [[base\gameplay\loot\tokens\consumables\inhalers]], {
        "any_inhaler_token", "healing_inhaler_token"
    } },
    { [[base\gameplay\loot\tokens\gadgets]], {
        "grenade_token", "mine_token"
    } },
    { [[base\gameplay\loot\tokens]], {
        "general_single_item_token", "generic_token_include", "long_distance_single_item"
    } },
    { [[base\gameplay\loot\tokens\misc]], {
        "junk_token", "large_junk_token", "medium_junk_token", "money_token", "small_junk_token"
    } },
    { [[base\gameplay\loot\tokens\weapons\melee]], {
        "baton_token", "katana_token", "knife_token", "one_hand_blade_token", "one_hand_blunt_token",
        "two_hand_blunt_token"
    } },
    { [[base\gameplay\loot\tokens\weapons\ranged]], {
        "assault_rifle_token", "handgun_token", "legendary_smartgun", "lightmachinegun_token", "precision_rifle_token",
        "revolver_token", "shotgun_dual_token", "shotgun_token", "sniper_rifle_token", "submachinegun_token"
    } },
    { [[base\items\interactive\accessories]], {
        "int_accessories_001__cellphone", "int_accessories_001__container_door_lock_key_a",
        "int_accessories_001__duffel_bag", "int_accessories_001__jaw_attachment", "int_accessories_001__johnnysguitar",
        "int_accessories_001__johnnysguitar_clean", "int_accessories_001__laptop_bag", "int_accessories_001__purse",
        "int_accessories_001__samuraiguitar", "int_accessories_001__samuraiguitar_clean",
        "int_accessories_001__toothbrush"
    } },
    { [[base\items\interactive\accessories\int_accessories_001__container_door_lock_key_a]], {
        "int_accessories_001__container_door_lock_key_a_part"
    } },
    { [[base\items\interactive\accessories\int_accessories_001__duffel_bag]], {
        "int_accessories_001__duffel_bag_part"
    } },
    { [[base\items\interactive\accessories\int_accessories_001__laptop_bag]], {
        "int_accessories_001__laptop_bag_part"
    } },
    { [[base\items\interactive\accessories\int_accessories_001__purse]], {
        "int_accessories_001__purse_part"
    } },
    { [[base\items\interactive\advertising]], {
        "int_advertising_001__end_of_world_sign_a_on_stick", "int_advertising_001__end_of_world_sign_b_on_stick",
        "int_advertising_001__end_of_world_sign_c", "int_advertising_001__fan_signboard_a",
        "int_advertising_001__fan_signboard_b", "int_advertising_001__fan_signboard_c",
        "int_advertising_001__fan_signboard_d", "int_advertising_002__advertising_lifted_a_horizontal",
        "int_advertising_002__advertising_lifted_a_vertical", "int_advertising_002__cp77_logo"
    } },
    { [[base\items\interactive\advertising\int_advertising_001__end_of_world_sign_a_on_stick]], {
        "int_advertising_001__end_of_world_sign_a_on_stick_part"
    } },
    { [[base\items\interactive\advertising\int_advertising_001__end_of_world_sign_b_on_stick]], {
        "int_advertising_001__end_of_world_sign_b_on_stick_part"
    } },
    { [[base\items\interactive\advertising\int_advertising_001__end_of_world_sign_c]], {
        "int_advertising_001__end_of_world_sign_c_part"
    } },
    { [[base\items\interactive\advertising\int_advertising_001__fan_signboard_b]], {
        "int_advertising_001__fan_signboard_b_part"
    } },
    { [[base\items\interactive\advertising\int_advertising_001__fan_signboard_c]], {
        "int_advertising_001__fan_signboard_c_part"
    } },
    { [[base\items\interactive\advertising\int_advertising_001__fan_signboard_d]], {
        "int_advertising_001__fan_signboard_d_part"
    } },
    { [[base\items\interactive\apparel]], {
        "int_apparel_001__braindance_headset", "int_apparel_001__lighter_a", "int_apparel_001__makeup_a_eyeliner",
        "int_apparel_002__aviators", "int_apparel_002__eyelash", "int_apparel_002__h0_001_ma_specs__silverhand",
        "int_apparel_002__makeup_d_compact", "int_apparel_002__silverhand_glasses", "int_apparel_002__umbrella_multi",
        "int_apparel_002__umbrella_small"
    } },
    { [[base\items\interactive\apparel\int_apparel_001__braindance_headset]], {
        "int_apparel_001__braindance_headset_part"
    } },
    { [[base\items\interactive\apparel\int_apparel_001__braindance_headset_fpp]], {
        "int_apparel_001__braindance_headset_fpp"
    } },
    { [[base\items\interactive\apparel\int_apparel_001__lighter_a]], {
        "int_apparel_001__lighter_a_part"
    } },
    { [[base\items\interactive\apparel\int_apparel_001__makeup_a_eyeliner]], {
        "int_apparel_001__makeup_a_eyeliner_part"
    } },
    { [[base\items\interactive\apparel\int_apparel_002__aviators]], {
        "aviators"
    } },
    { [[base\items\interactive\apparel\int_apparel_002_umbrella_multi]], {
        "int_apparel_002__umbrella_multi", "int_apparel_002__umbrella_multi_crowd"
    } },
    { [[base\items\interactive\architecture]], {
        "int_architecture_001__crane_large_b_lift_a_arm_a", "int_architecture_001__crane_large_b_lift_a_arm_b",
        "int_architecture_001__crane_large_b_lift_a_base"
    } },
    { [[base\items\interactive\architecture\int_architecture_001__crane_large_b_lift_a_arm_a]], {
        "int_architecture_001__crane_large_b_lift_a_arm_a_part"
    } },
    { [[base\items\interactive\architecture\int_architecture_001__crane_large_b_lift_a_arm_b]], {
        "int_architecture_001__crane_large_b_lift_a_arm_b_part"
    } },
    { [[base\items\interactive\architecture\int_architecture_001__crane_large_b_lift_a_base]], {
        "int_architecture_001__crane_large_b_lift_a_base_part"
    } },
    { [[base\items\interactive\common]], {
        "int_common_002__generic_ladder_d_sliding"
    } },
    { [[base\items\interactive\containers]], {
        "int_container_001__cargo_freight_a", "int_container_001__chinese_pottery_a_incense_stick_a",
        "int_container_001__medicine_bottle_e", "int_container_001__medicine_bottle_e_lite",
        "int_container_001__medicine_bottle_g", "int_container_002__cargo_freight_b",
        "int_container_002__electronics_bucket_a", "int_container_003__cargo_freight_c",
        "int_containers_001__arasaka_chip_container_a", "int_containers_001__bucket_c",
        "int_containers_001__bucket_c_handle_a", "int_containers_001__cardboard_box_01_e_lid",
        "int_containers_001__cardboard_box_01_e_opened", "int_containers_001__cardboard_box_01_f_lid",
        "int_containers_001__cardboard_box_01_f_opened", "int_containers_001__cardboard_box_01_g",
        "int_containers_001__cardboard_box_01_g_opened", "int_containers_001__cardboard_box_01_h",
        "int_containers_001__cardboard_box_01_h_opened", "int_containers_001__cardboard_box_01_i",
        "int_containers_001__cardboard_box_01_i_opened", "int_containers_001__cardboard_box_01_j",
        "int_containers_001__cardboard_box_01_j_opened", "int_containers_001__cardboard_box_01_k",
        "int_containers_001__cardboard_box_02_e_lid", "int_containers_001__cardboard_box_02_e_opened",
        "int_containers_001__cardboard_box_02_f_lid", "int_containers_001__cardboard_box_02_f_opened",
        "int_containers_001__cardboard_box_02_g", "int_containers_001__cardboard_box_02_g_opened",
        "int_containers_001__cardboard_box_02_h", "int_containers_001__cardboard_box_02_h_opened",
        "int_containers_001__cardboard_box_02_i", "int_containers_001__cardboard_box_02_i_opened",
        "int_containers_001__cardboard_box_02_j", "int_containers_001__cardboard_box_02_j_opened",
        "int_containers_001__cardboard_box_02_k", "int_containers_001__chinese_pottery_b_bowl",
        "int_containers_001__dancing_cage_a", "int_containers_001__delivery_crate_d",
        "int_containers_001__delivery_crate_e", "int_containers_001__delivery_crate_f",
        "int_containers_001__delivery_crate_j", "int_containers_001__delivery_crate_k",
        "int_containers_001__delivery_crate_l", "int_containers_001__fuel_tank_a_valve",
        "int_containers_001__glass_jar_a", "int_containers_001__laundry_basket_a_full_a",
        "int_containers_001__medicine_bottle_a", "int_containers_001__medicine_bottle_b",
        "int_containers_001__medicine_bottle_d", "int_containers_001__medicine_bottle_e",
        "int_containers_001__medicine_bottle_e_pill_a", "int_containers_001__pipes_lab_boiler_a",
        "int_containers_001__rich_vase_large_c", "int_containers_002__bucket_b_cinematic",
        "int_containers_002__cargo_crate_a_lid_a", "int_containers_002__guitar_case_a",
        "int_containers_002__guitar_case_b", "int_containers_002__lootable_weapon_case_small_a",
        "int_containers_002__military_case_b", "int_containers_002__military_case_g",
        "int_containers_002__military_case_l", "int_containers_002__postal_box_g", "int_containers_002__suitcase_a",
        "int_containers_002__suitcase_b", "int_containers_002__toolbox_c"
    } },
    { [[base\items\interactive\containers\int_container_001__chinese_pottery_a_incense_stick_a]], {
        "int_container_001__chinese_pottery_a_incense_stick_a_part"
    } },
    { [[base\items\interactive\containers\int_containers_001__arasaka_chip_container_a]], {
        "int_containers_001__arasaka_chip_container_a_part"
    } },
    { [[base\items\interactive\containers\int_containers_001__bucket_c]], {
        "int_containers_001__bucket_c_part"
    } },
    { [[base\items\interactive\containers\int_containers_001__chinese_pottery_b_bowl]], {
        "int_containers_001__chinese_pottery_b_bowl_part"
    } },
    { [[base\items\interactive\containers\int_containers_001__dancing_cage_a]], {
        "int_containers_001__dancing_cage_a_part"
    } },
    { [[base\items\interactive\containers\int_containers_001__delivery_crate_d]], {
        "int_containers_001__delivery_crate_d_part"
    } },
    { [[base\items\interactive\containers\int_containers_001__delivery_crate_e]], {
        "int_containers_001__delivery_crate_e_part"
    } },
    { [[base\items\interactive\containers\int_containers_001__delivery_crate_f]], {
        "int_containers_001__delivery_crate_f_part"
    } },
    { [[base\items\interactive\containers\int_containers_001__delivery_crate_j]], {
        "int_containers_001__delivery_crate_j_part"
    } },
    { [[base\items\interactive\containers\int_containers_001__delivery_crate_k]], {
        "int_containers_001__delivery_crate_k_part"
    } },
    { [[base\items\interactive\containers\int_containers_001__delivery_crate_l]], {
        "int_containers_001__delivery_crate_l_part"
    } },
    { [[base\items\interactive\containers\int_containers_001__fuel_tank_a_valve]], {
        "int_containers_001__fuel_tank_a_valve_part"
    } },
    { [[base\items\interactive\containers\int_containers_001__glass_jar_a]], {
        "int_containers_001__glass_jar_a_part"
    } },
    { [[base\items\interactive\containers\int_containers_001__laundry_basket_a_full_a]], {
        "int_containers_001__laundry_basket_a_full_a_part"
    } },
    { [[base\items\interactive\containers\int_containers_001__medicine_bottle_a]], {
        "int_containers_001__medicine_bottle_a_part"
    } },
    { [[base\items\interactive\containers\int_containers_001__medicine_bottle_b]], {
        "int_containers_001__medicine_bottle_b_part"
    } },
    { [[base\items\interactive\containers\int_containers_001__medicine_bottle_d]], {
        "int_containers_001__medicine_bottle_d_part"
    } },
    { [[base\items\interactive\containers\int_containers_001__medicine_bottle_e]], {
        "int_containers_001__medicine_bottle_e_part"
    } },
    { [[base\items\interactive\containers\int_containers_001__medicine_bottle_e_pill_a]], {
        "int_containers_001__medicine_bottle_e_pill_a_part"
    } },
    { [[base\items\interactive\containers\int_containers_001__pipes_lab_boiler_a]], {
        "int_containers_001__pipes_lab_boiler_a_part"
    } },
    { [[base\items\interactive\containers\int_containers_001__rich_vase_large_c]], {
        "int_containers_001__rich_vase_large_c_part"
    } },
    { [[base\items\interactive\dining_accessories]], {
        "int_dining_accessories_001__bar_asset_e_ice_bucket_a", "int_dining_accessories_001__bar_asset_e_ice_bucket_b",
        "int_dining_accessories_001__bar_asset_g_ice_cube", "int_dining_accessories_001__bar_asset_h_sponge",
        "int_dining_accessories_001__cooking_pan_c", "int_dining_accessories_001__cooking_pan_c_asian_street_food_g",
        "int_dining_accessories_001__cooking_pan_c_lite", "int_dining_accessories_001__glass_a",
        "int_dining_accessories_001__glass_b", "int_dining_accessories_001__glass_c_empty",
        "int_dining_accessories_001__glass_c_sundae_a", "int_dining_accessories_001__glass_d_wine",
        "int_dining_accessories_001__glass_e_champagne", "int_dining_accessories_001__glass_f_whiskey",
        "int_dining_accessories_001__glass_f_whiskey_fillable", "int_dining_accessories_001__glass_f_whiskey_lite",
        "int_dining_accessories_001__glass_g_vodka", "int_dining_accessories_001__kitchen_cleaver_a",
        "int_dining_accessories_001__kitchen_knife_b", "int_dining_accessories_001__kitchen_tray_a",
        "int_dining_accessories_001__kitchen_tray_d", "int_dining_accessories_001__kitchen_tray_e",
        "int_dining_accessories_001__kitchen_tray_lizzies", "int_dining_accessories_001__kitchen_utensil_b",
        "int_dining_accessories_001__kitchen_utensil_c", "int_dining_accessories_001__kitchen_utensil_e",
        "int_dining_accessories_001__plate_a", "int_dining_accessories_001__poor_cutlery_a_spoon",
        "int_dining_accessories_001__poor_cutlery_b_fork", "int_dining_accessories_001__poor_cutlery_c_knife",
        "int_dining_accessories_001__sake_a_bottle", "int_dining_accessories_001__sake_a_cup_a",
        "int_dining_accessories_001__sake_a_cup_b", "int_dining_accessories_001__tableware_entropy_a_mug_a",
        "int_dining_accessories_001__tableware_entropy_a_mug_b", "int_dining_accessories_001__tableware_kitsch_a_mug_a",
        "int_dining_accessories_001__tableware_kitsch_a_mug_b", "int_dining_accessories_001__whetstone_a",
        "int_dining_accessories_002__bar_asset_a_boston_shaker",
        "int_dining_accessories_002__bar_asset_b_french_shaker", "int_dining_accessories_002__bar_asset_c_cloth_rag",
        "int_dining_accessories_002__bar_asset_d_ice_pincer", "int_dining_accessories_002__bar_asset_f_ice_cube_set",
        "int_dining_accessories_002__poor_cutlery_g_chopstick",
        "int_dining_accessories_002__poor_cutlery_g_chopstick_lite"
    } },
    { [[base\items\interactive\dining_accessories\int_dining_accessories_001__bar_asset_e_ice_bucket_a]], {
        "int_dining_accessories_001__bar_asset_e_ice_bucket_a_part"
    } },
    { [[base\items\interactive\dining_accessories\int_dining_accessories_001__bar_asset_e_ice_bucket_b]], {
        "int_dining_accessories_001__bar_asset_e_ice_bucket_b_part"
    } },
    { [[base\items\interactive\dining_accessories\int_dining_accessories_001__bar_asset_g_ice_cube]], {
        "int_dining_accessories_001__bar_asset_g_ice_cube_part"
    } },
    { [[base\items\interactive\dining_accessories\int_dining_accessories_001__bar_asset_h_sponge]], {
        "int_dining_accessories_001__bar_asset_h_sponge_part"
    } },
    { [[base\items\interactive\dining_accessories\int_dining_accessories_001__cooking_pan_c]], {
        "int_dining_accessories_001__cooking_pan_c_part"
    } },
    { [[base\items\interactive\dining_accessories\int_dining_accessories_001__glass_a]], {
        "int_dining_accessories_001__glass_a_part"
    } },
    { [[base\items\interactive\dining_accessories\int_dining_accessories_001__glass_b]], {
        "int_dining_accessories_001__glass_b_part"
    } },
    { [[base\items\interactive\dining_accessories\int_dining_accessories_001__glass_c_empty]], {
        "int_dining_accessories_001__glass_c_empty_part"
    } },
    { [[base\items\interactive\dining_accessories\int_dining_accessories_001__glass_d_wine]], {
        "int_dining_accessories_001__glass_d_wine_part"
    } },
    { [[base\items\interactive\dining_accessories\int_dining_accessories_001__glass_e_champagne]], {
        "int_dining_accessories_001__glass_e_champagne_part"
    } },
    { [[base\items\interactive\dining_accessories\int_dining_accessories_001__glass_f_whiskey]], {
        "int_dining_accessories_001__glass_f_whiskey_part"
    } },
    { [[base\items\interactive\dining_accessories\int_dining_accessories_001__glass_g_vodka]], {
        "int_dining_accessories_001__glass_g_vodka_part"
    } },
    { [[base\items\interactive\dining_accessories\int_dining_accessories_001__kitchen_cleaver_a]], {
        "int_dining_accessories_001__kitchen_cleaver_a_part"
    } },
    { [[base\items\interactive\dining_accessories\int_dining_accessories_001__kitchen_knife_b]], {
        "int_dining_accessories_001__kitchen_knife_b_part"
    } },
    { [[base\items\interactive\dining_accessories\int_dining_accessories_001__kitchen_tray_a]], {
        "int_dining_accessories_001__kitchen_tray_a_part"
    } },
    { [[base\items\interactive\dining_accessories\int_dining_accessories_001__kitchen_tray_d]], {
        "int_dining_accessories_001__kitchen_tray_d_part"
    } },
    { [[base\items\interactive\dining_accessories\int_dining_accessories_001__kitchen_tray_e]], {
        "int_dining_accessories_001__kitchen_tray_e_part"
    } },
    { [[base\items\interactive\dining_accessories\int_dining_accessories_001__kitchen_tray_lizzies]], {
        "int_dining_accessories_001__kitchen_tray_lizzies_part"
    } },
    { [[base\items\interactive\dining_accessories\int_dining_accessories_001__kitchen_utensil_b]], {
        "int_dining_accessories_001__kitchen_utensil_b_part"
    } },
    { [[base\items\interactive\dining_accessories\int_dining_accessories_001__kitchen_utensil_c]], {
        "int_dining_accessories_001__kitchen_utensil_c_part"
    } },
    { [[base\items\interactive\dining_accessories\int_dining_accessories_001__kitchen_utensil_e]], {
        "int_dining_accessories_001__kitchen_utensil_e_part"
    } },
    { [[base\items\interactive\dining_accessories\int_dining_accessories_001__plate_a]], {
        "int_dining_accessories_001__plate_a_part"
    } },
    { [[base\items\interactive\dining_accessories\int_dining_accessories_001__poor_cutlery_a_spoon]], {
        "int_dining_accessories_001__poor_cutlery_a_spoon_part"
    } },
    { [[base\items\interactive\dining_accessories\int_dining_accessories_001__poor_cutlery_b_fork]], {
        "int_dining_accessories_001__poor_cutlery_b_fork_part"
    } },
    { [[base\items\interactive\dining_accessories\int_dining_accessories_001__poor_cutlery_c_knife]], {
        "int_dining_accessories_001__poor_cutlery_c_knife_part"
    } },
    { [[base\items\interactive\dining_accessories\int_dining_accessories_001__sake_a_bottle]], {
        "int_dining_accessories_001__sake_a_bottle_part"
    } },
    { [[base\items\interactive\dining_accessories\int_dining_accessories_001__sake_a_cup_a]], {
        "int_dining_accessories_001__sake_a_cup_a_part"
    } },
    { [[base\items\interactive\dining_accessories\int_dining_accessories_001__sake_a_cup_b]], {
        "int_dining_accessories_001__sake_a_cup_b_part"
    } },
    { [[base\items\interactive\dining_accessories\int_dining_accessories_001__tableware_entropy_a_mug_a]], {
        "int_dining_accessories_001__tableware_entropy_a_mug_a_part"
    } },
    { [[base\items\interactive\dining_accessories\int_dining_accessories_001__tableware_entropy_a_mug_b]], {
        "int_dining_accessories_001__tableware_entropy_a_mug_b_part"
    } },
    { [[base\items\interactive\dining_accessories\int_dining_accessories_001__tableware_kitsch_a_mug_a]], {
        "int_dining_accessories_001__tableware_kitsch_a_mug_a_part"
    } },
    { [[base\items\interactive\dining_accessories\int_dining_accessories_001__tableware_kitsch_a_mug_b]], {
        "int_dining_accessories_001__tableware_kitsch_a_mug_b_part"
    } },
    { [[base\items\interactive\dining_accessories\int_dining_accessories_001__whetstone_a]], {
        "int_dining_accessories_001__whetstone_a_part"
    } },
    { [[base\items\interactive\doors]], {
        "int_doors_001__metal_sliding_gate_f_mechanics", "int_doors_001__metal_sliding_gate_f_mechanics_solid",
        "int_doors_001__metal_sliding_gate_g_door", "int_doors_001__metal_sliding_gate_g_door_solid",
        "int_doors_002__cabinet_glass", "int_doors_002__delamain_single_sliding_door_a",
        "int_doors_002__door_neokitsch_villa", "int_doors_002__int_mlt_orbital_station_a_hatch_gate",
        "int_doors_002__space_shuttle_single_sliding_door_a", "int_doors_002__space_shuttle_single_sliding_door_b"
    } },
    { [[base\items\interactive\electronics]], {
        "int_electronics_001__braindance_rec_case_a_closed", "int_electronics_001__braindance_rec_case_a_packaged",
        "int_electronics_001__coffee_machine_b_pot_a", "int_electronics_001__credit_chip_a",
        "int_electronics_001__device_neokitsch_a_alarm", "int_electronics_001__device_neokitsch_b_switch",
        "int_electronics_001__device_neokitsch_c_elevator_inside",
        "int_electronics_001__device_neokitsch_c_elevator_outside", "int_electronics_001__hand_scanner_a",
        "int_electronics_001__id_card_chip_a_regular_86x54x2", "int_electronics_001__id_card_chip_b_special_86x54x2",
        "int_electronics_001__industrial_cooking_appliance_b_cap_a",
        "int_electronics_001__industrial_cooking_appliance_b_str_a",
        "int_electronics_001__industrial_cooking_appliance_e", "int_electronics_001__nomad_radio_a",
        "int_electronics_001__poor_airconditioner_a", "int_electronics_001__poor_airconditioner_b",
        "int_electronics_001__poor_home_electronic_small_a", "int_electronics_001__rc_controller_a",
        "int_electronics_001__rich_airconditioner_a", "int_electronics_001__rich_airconditioner_b",
        "int_electronics_001__rich_airconditioner_c", "int_electronics_001__router_a", "int_electronics_001__shard_a",
        "int_electronics_001__shard_a_lite", "int_electronics_001__shard_b", "int_electronics_001__shard_box_a",
        "int_electronics_001__shard_c", "int_electronics_001__shard_d", "int_electronics_001__smoke_machine_a",
        "int_electronics_001__sprinkler_a", "int_electronics_001__tablet_a_entropy",
        "int_electronics_001__tablet_b_kitsch", "int_electronics_001__tablet_c_neo_military",
        "int_electronics_001__tablet_d_neo_kistch", "int_electronics_002__arasaka_security_gate_a",
        "int_electronics_002__braindance_rec_case_a_open", "int_electronics_002__cable_medical_high_power_c",
        "int_electronics_002__cash_register_a", "int_electronics_002__circuit_device",
        "int_electronics_002__coffee_machine_b_pot_a", "int_electronics_002__corpo_security_camera_d",
        "int_electronics_002__corpo_security_camera_d_vertical", "int_electronics_002__diagnostic_device_a",
        "int_electronics_002__electric_box_entropy_a", "int_electronics_002__electric_box_kitsch_a",
        "int_electronics_002__electric_box_neokitsch_a", "int_electronics_002__electric_box_neomilitary_a",
        "int_electronics_002__fuse_box_module_02_a_fuses", "int_electronics_002__game_machine",
        "int_electronics_002__military_grade_laptop_a",
        "int_electronics_002__poor_industrial_electronic_a_speaker_membrane",
        "int_electronics_002__poor_industrial_electronic_b_speaker_membrane",
        "int_electronics_002__poor_refrigerator_b", "int_electronics_002__rc_controller_a",
        "int_electronics_002__router_a", "int_electronics_002__security_surveillance_camera_c",
        "int_electronics_002__security_surveillance_camera_d", "int_electronics_002__surgical_chair_a_aa",
        "int_electronics_002__surgical_chair_a_aa_mirrored", "int_electronics_002__surgical_chair_b_aa",
        "int_electronics_002__surgical_machine_a", "int_electronics_002__vending_machine_n_door",
        "int_electronics_002__water_sprinkler"
    } },
    { [[base\items\interactive\electronics\int_electronics_001__braindance_rec_case_a_closed]], {
        "int_electronics_001__braindance_rec_case_a_closed_part"
    } },
    { [[base\items\interactive\electronics\int_electronics_001__braindance_rec_case_a_packaged]], {
        "int_electronics_001__braindance_rec_case_a_packaged_part"
    } },
    { [[base\items\interactive\electronics\int_electronics_001__coffee_machine_b_pot_a]], {
        "int_electronics_001__coffee_machine_b_pot_a_part"
    } },
    { [[base\items\interactive\electronics\int_electronics_001__credit_chip_a]], {
        "int_electronics_001__credit_chip_a_part"
    } },
    { [[base\items\interactive\electronics\int_electronics_001__device_neokitsch_a_alarm]], {
        "int_electronics_001__device_neokitsch_a_alarm_part"
    } },
    { [[base\items\interactive\electronics\int_electronics_001__device_neokitsch_b_switch]], {
        "int_electronics_001__device_neokitsch_b_switch_part"
    } },
    { [[base\items\interactive\electronics\int_electronics_001__device_neokitsch_c_elevator_inside]], {
        "int_electronics_001__device_neokitsch_c_elevator_inside_part"
    } },
    { [[base\items\interactive\electronics\int_electronics_001__device_neokitsch_c_elevator_outside]], {
        "int_electronics_001__device_neokitsch_c_elevator_outside_part"
    } },
    { [[base\items\interactive\electronics\int_electronics_001__hand_scanner_a]], {
        "int_electronics_001__hand_scanner_a_part"
    } },
    { [[base\items\interactive\electronics\int_electronics_001__id_card_chip_a_regular_86x54x2]], {
        "int_electronics_001__id_card_chip_a_regular_86x54x2_part"
    } },
    { [[base\items\interactive\electronics\int_electronics_001__id_card_chip_b_special_86x54x2]], {
        "int_electronics_001__id_card_chip_b_special_86x54x2_part"
    } },
    { [[base\items\interactive\electronics\int_electronics_001__industrial_cooking_appliance_b_cap_a]], {
        "int_electronics_001__industrial_cooking_appliance_b_cap_a_part"
    } },
    { [[base\items\interactive\electronics\int_electronics_001__industrial_cooking_appliance_b_strainer_a]], {
        "int_electronics_001__industrial_cooking_appliance_b_strainer_a_part"
    } },
    { [[base\items\interactive\electronics\int_electronics_001__industrial_cooking_appliance_e]], {
        "int_electronics_001__industrial_cooking_appliance_e_part"
    } },
    { [[base\items\interactive\electronics\int_electronics_001__nomad_radio_a]], {
        "int_electronics_001__nomad_radio_a_part"
    } },
    { [[base\items\interactive\electronics\int_electronics_001__poor_airconditioner_a]], {
        "air_conditioner_slots", "int_electronics_001__poor_airconditioner_a_part"
    } },
    { [[base\items\interactive\electronics\int_electronics_001__poor_airconditioner_b]], {
        "int_electronics_001__poor_airconditioner_b_part"
    } },
    { [[base\items\interactive\electronics\int_electronics_001__poor_home_electronic_small_a]], {
        "int_electronics_001__poor_home_electronic_small_a_part"
    } },
    { [[base\items\interactive\electronics\int_electronics_001__rc_controller_a]], {
        "int_electronics_001__rc_controller_a_part"
    } },
    { [[base\items\interactive\electronics\int_electronics_001__rich_airconditioner_a]], {
        "int_electronics_001__rich_airconditioner_a_part"
    } },
    { [[base\items\interactive\electronics\int_electronics_001__rich_airconditioner_b]], {
        "int_electronics_001__rich_airconditioner_b_part"
    } },
    { [[base\items\interactive\electronics\int_electronics_001__rich_airconditioner_c]], {
        "int_electronics_001__rich_airconditioner_c_part"
    } },
    { [[base\items\interactive\electronics\int_electronics_001__router_a]], {
        "int_electronics_001__router_a_part"
    } },
    { [[base\items\interactive\electronics\int_electronics_001__shard_a]], {
        "int_electronics_001__shard_a_part"
    } },
    { [[base\items\interactive\electronics\int_electronics_001__shard_b]], {
        "int_electronics_001__shard_b_part"
    } },
    { [[base\items\interactive\electronics\int_electronics_001__shard_box_a_neomilitary]], {
        "int_electronics_001__shard_box_a_neomilitary_part"
    } },
    { [[base\items\interactive\electronics\int_electronics_001__shard_c]], {
        "int_electronics_001__shard_c_part"
    } },
    { [[base\items\interactive\electronics\int_electronics_001__shard_d]], {
        "int_electronics_001__shard_d_part"
    } },
    { [[base\items\interactive\electronics\int_electronics_001__smoke_machine_a]], {
        "int_electronics_001__smoke_machine_a_part"
    } },
    { [[base\items\interactive\electronics\int_electronics_001__sprinkler_a]], {
        "int_electronics_001__sprinkler_a_part"
    } },
    { [[base\items\interactive\electronics\int_electronics_001__tablet_a_entropy]], {
        "int_electronics_001__tablet_a_entropy_part"
    } },
    { [[base\items\interactive\electronics\int_electronics_001__tablet_b_kitsch]], {
        "int_electronics_001__tablet_b_kitsch_part"
    } },
    { [[base\items\interactive\electronics\int_electronics_001__tablet_c_neo_military]], {
        "int_electronics_001__tablet_c_neo_military_part"
    } },
    { [[base\items\interactive\electronics\int_electronics_001__tablet_d_neo_kistch]], {
        "int_electronics_001__tablet_d_neo_kistch_part"
    } },
    { [[base\items\interactive\electronics\netrunners_nest_vent]], {
        "netrunners_nest_vent_appearance"
    } },
    { [[base\items\interactive\food]], {
        "int_food_001__asian_street_food_a_single", "int_food_001__asian_street_food_f_a",
        "int_food_001__drink_bottle_a_water", "int_food_001__drink_bottle_b_cork_a",
        "int_food_001__drink_bottle_b_wine", "int_food_001__drink_bottle_c_vodka",
        "int_food_001__drink_bottle_d_champagne", "int_food_001__drink_bottle_e_beer",
        "int_food_001__drink_bottle_e_cap_a", "int_food_001__drink_bottle_f_champagne",
        "int_food_001__drink_bottle_g_vodka", "int_food_001__drink_bottle_h_tequila",
        "int_food_001__drink_bottle_i_beer", "int_food_001__drink_bottle_i_beer_small",
        "int_food_001__drink_bottle_j_beer", "int_food_001__drink_bottle_j_beer_small",
        "int_food_001__drink_bottle_k_beer", "int_food_001__drink_bottle_l_whiskey",
        "int_food_001__drink_bottle_m_whiskey", "int_food_001__drink_bottle_m_whiskey_no_cap",
        "int_food_001__drink_bottle_n_water", "int_food_001__drink_bottle_o_rum",
        "int_food_001__fancy_food_1_a_prawn_a", "int_food_001__mixed_fast_food_c_sandwich_half",
        "int_food_001__mixed_fast_food_d_burger", "int_food_001__mixed_fast_food_e_burger_half",
        "int_food_001__mixed_fast_food_e_burger_half_large", "int_food_001__mixed_fast_food_f_fries_plate",
        "int_food_001__mixed_fast_food_g_fries_cone", "int_food_001__mixed_fast_food_h_hotdog_whole",
        "int_food_001__mixed_fast_food_i_hotdog_half", "int_food_001__mixed_fast_food_m_frie",
        "int_food_001__mixed_fast_food_n_burger_piece_b", "int_food_001__mixed_fast_food_p_sausage_whole",
        "int_food_001__mixed_street_food_k_pizza_quarter", "int_food_001__mixed_street_food_k_pizza_slice",
        "int_food_001__mixed_street_food_m_pizza_half", "int_food_001__soda_can_a", "int_food_001__soda_can_b",
        "int_food_001__soda_can_c", "int_food_001__soda_can_c_trash", "int_food_001__soda_can_d",
        "int_food_001__soda_can_e", "int_food_001__soda_can_f", "int_food_001__soda_can_f_lite",
        "int_food_001__synthetic_can", "int_food_001__synthetic_can_j_soda_trash",
        "int_food_001__synthetic_food_a_burrito_a", "int_food_001__synthetic_food_a_burrito_b",
        "int_food_001__synthetic_food_a_burrito_c", "int_food_001__synthetic_food_a_taco_a",
        "int_food_001__synthetic_food_a_taco_b", "int_food_001__synthetic_food_a_taco_c",
        "int_food_001__synthetic_food_a_taco_d", "int_food_001__synthetic_meat_can_a",
        "int_food_001__synthetic_meat_can_a_open", "int_food_001__takeout_cup_a_small",
        "int_food_001__takeout_cup_a_small_lite", "int_food_001__takeout_cup_b_small",
        "int_food_001__takeout_cup_f_simple_empty", "int_food_002__bottle_of_bourbon_a",
        "int_food_002__drink_bottle_o_rum", "int_food_002__mixed_fast_food_k_takeout",
        "int_food_002__organic_meal_j_takeout", "int_food_002__synthetic_meat_can_a"
    } },
    { [[base\items\interactive\food\int_food_001__asian_street_food_a_single]], {
        "int_food_001__asian_street_food_a_single_part"
    } },
    { [[base\items\interactive\food\int_food_001__asian_street_food_f_a]], {
        "int_food_001__asian_street_food_f_a_part"
    } },
    { [[base\items\interactive\food\int_food_001__drink_bottle_a_water]], {
        "int_food_001__drink_bottle_a_water_part"
    } },
    { [[base\items\interactive\food\int_food_001__drink_bottle_b_cork_a]], {
        "int_food_001__drink_bottle_b_cork_a_part"
    } },
    { [[base\items\interactive\food\int_food_001__drink_bottle_b_wine]], {
        "int_food_001__drink_bottle_b_wine_part"
    } },
    { [[base\items\interactive\food\int_food_001__drink_bottle_c_vodka]], {
        "int_food_001__drink_bottle_c_vodka_part"
    } },
    { [[base\items\interactive\food\int_food_001__drink_bottle_d_champagne]], {
        "int_food_001__drink_bottle_d_champagne_part"
    } },
    { [[base\items\interactive\food\int_food_001__drink_bottle_e_beer]], {
        "int_food_001__drink_bottle_e_beer_part"
    } },
    { [[base\items\interactive\food\int_food_001__drink_bottle_e_cap_a]], {
        "int_food_001__drink_bottle_e_cap_a_part"
    } },
    { [[base\items\interactive\food\int_food_001__drink_bottle_f_champagne]], {
        "int_food_001__drink_bottle_f_champagne_part"
    } },
    { [[base\items\interactive\food\int_food_001__drink_bottle_g_vodka]], {
        "int_food_001__drink_bottle_g_vodka_part"
    } },
    { [[base\items\interactive\food\int_food_001__drink_bottle_h_tequila]], {
        "int_food_001__drink_bottle_h_tequila_part"
    } },
    { [[base\items\interactive\food\int_food_001__drink_bottle_i_beer]], {
        "int_food_001__drink_bottle_i_beer_part"
    } },
    { [[base\items\interactive\food\int_food_001__drink_bottle_i_beer_censored]], {
        "int_food_001__drink_bottle_i_beer_censored_part"
    } },
    { [[base\items\interactive\food\int_food_001__drink_bottle_i_beer_small]], {
        "int_food_001__drink_bottle_i_beer_small_part"
    } },
    { [[base\items\interactive\food\int_food_001__drink_bottle_j_beer]], {
        "int_food_001__drink_bottle_j_beer_part"
    } },
    { [[base\items\interactive\food\int_food_001__drink_bottle_j_beer_small]], {
        "int_food_001__drink_bottle_j_beer_small_part"
    } },
    { [[base\items\interactive\food\int_food_001__drink_bottle_k_beer]], {
        "int_food_001__drink_bottle_k_beer_part"
    } },
    { [[base\items\interactive\food\int_food_001__drink_bottle_l_whiskey]], {
        "int_food_001__drink_bottle_l_whiskey_part"
    } },
    { [[base\items\interactive\food\int_food_001__drink_bottle_m_whiskey]], {
        "int_food_001__drink_bottle_m_whiskey_part"
    } },
    { [[base\items\interactive\food\int_food_001__drink_bottle_m_whiskey_no_cap]], {
        "int_food_001__drink_bottle_m_whiskey_no_cap_part"
    } },
    { [[base\items\interactive\food\int_food_001__drink_bottle_n_water]], {
        "int_food_001__drink_bottle_n_water_part"
    } },
    { [[base\items\interactive\food\int_food_001__drink_bottle_o_rum]], {
        "int_food_001__drink_bottle_o_rum_part"
    } },
    { [[base\items\interactive\food\int_food_001__fancy_food_1_a_prawn_a]], {
        "int_food_001__fancy_food_1_a_prawn_a_part"
    } },
    { [[base\items\interactive\food\int_food_001__mixed_fast_food_c_sandwich_half]], {
        "int_food_001__mixed_fast_food_c_sandwich_half_part"
    } },
    { [[base\items\interactive\food\int_food_001__mixed_fast_food_d_burger]], {
        "int_food_001__mixed_fast_food_d_burger_part"
    } },
    { [[base\items\interactive\food\int_food_001__mixed_fast_food_e_burger_half]], {
        "int_food_001__mixed_fast_food_e_burger_half_part"
    } },
    { [[base\items\interactive\food\int_food_001__mixed_fast_food_e_burger_half_large]], {
        "int_food_001__mixed_fast_food_e_burger_half_large_part"
    } },
    { [[base\items\interactive\food\int_food_001__mixed_fast_food_f_fries_plate]], {
        "int_food_001__mixed_fast_food_f_fries_plate_part"
    } },
    { [[base\items\interactive\food\int_food_001__mixed_fast_food_g_fries_cone]], {
        "int_food_001__mixed_fast_food_g_fries_cone_part"
    } },
    { [[base\items\interactive\food\int_food_001__mixed_fast_food_h_hotdog_whole]], {
        "int_food_001__mixed_fast_food_h_hotdog_whole_part"
    } },
    { [[base\items\interactive\food\int_food_001__mixed_fast_food_i_hotdog_half]], {
        "int_food_001__mixed_fast_food_i_hotdog_half_part"
    } },
    { [[base\items\interactive\food\int_food_001__mixed_fast_food_m_frie]], {
        "int_food_001__mixed_fast_food_m_frie_part"
    } },
    { [[base\items\interactive\food\int_food_001__mixed_fast_food_n_burger_piece_b]], {
        "int_food_001__mixed_fast_food_n_burger_piece_b_part"
    } },
    { [[base\items\interactive\food\int_food_001__mixed_fast_food_p_sausage_whole]], {
        "int_food_001__mixed_fast_food_p_sausage_whole_part"
    } },
    { [[base\items\interactive\food\int_food_001__mixed_street_food_c_rice_bun]], {
        "int_food_001__popcorn"
    } },
    { [[base\items\interactive\food\int_food_001__mixed_street_food_k_pizza_quarter]], {
        "int_food_001__mixed_street_food_k_pizza_quarter_part"
    } },
    { [[base\items\interactive\food\int_food_001__mixed_street_food_k_pizza_slice]], {
        "int_food_001__mixed_street_food_k_pizza_slice_part"
    } },
    { [[base\items\interactive\food\int_food_001__mixed_street_food_m_pizza_half]], {
        "int_food_001__mixed_street_food_m_pizza_half_part"
    } },
    { [[base\items\interactive\food\int_food_001__soda_can_a]], {
        "int_food_001__soda_can_a_part"
    } },
    { [[base\items\interactive\food\int_food_001__soda_can_b]], {
        "int_food_001__soda_can_b_part"
    } },
    { [[base\items\interactive\food\int_food_001__soda_can_c]], {
        "int_food_001__soda_can_c_part"
    } },
    { [[base\items\interactive\food\int_food_001__soda_can_c_trash]], {
        "int_food_001__soda_can_c_trash_part"
    } },
    { [[base\items\interactive\food\int_food_001__soda_can_d]], {
        "int_food_001__soda_can_d_part"
    } },
    { [[base\items\interactive\food\int_food_001__soda_can_e]], {
        "int_food_001__soda_can_e_part"
    } },
    { [[base\items\interactive\food\int_food_001__soda_can_f]], {
        "int_food_001__soda_can_f_part"
    } },
    { [[base\items\interactive\food\int_food_001__synthetic_can]], {
        "int_food_001__synthetic_can_part"
    } },
    { [[base\items\interactive\food\int_food_001__synthetic_can_j_soda_trash]], {
        "int_food_001__synthetic_can_j_soda_trash_part"
    } },
    { [[base\items\interactive\food\int_food_001__synthetic_food_a_burrito_a]], {
        "int_food_001__synthetic_food_a_burrito_a_part"
    } },
    { [[base\items\interactive\food\int_food_001__synthetic_food_a_burrito_b]], {
        "int_food_001__synthetic_food_a_burrito_b_part"
    } },
    { [[base\items\interactive\food\int_food_001__synthetic_food_a_burrito_c]], {
        "int_food_001__synthetic_food_a_burrito_c_part"
    } },
    { [[base\items\interactive\food\int_food_001__synthetic_food_a_taco_a]], {
        "int_food_001__synthetic_food_a_taco_a_part"
    } },
    { [[base\items\interactive\food\int_food_001__synthetic_food_a_taco_b]], {
        "int_food_001__synthetic_food_a_taco_b_part"
    } },
    { [[base\items\interactive\food\int_food_001__synthetic_food_a_taco_c]], {
        "int_food_001__synthetic_food_a_taco_c_part"
    } },
    { [[base\items\interactive\food\int_food_001__synthetic_food_a_taco_d]], {
        "int_food_001__synthetic_food_a_taco_d_part"
    } },
    { [[base\items\interactive\food\int_food_001__synthetic_meat_can_a]], {
        "int_food_001__synthetic_meat_can_a_part"
    } },
    { [[base\items\interactive\food\int_food_001__synthetic_meat_can_a_open]], {
        "int_food_001__synthetic_meat_can_a_open_part"
    } },
    { [[base\items\interactive\food\int_food_001__takeout_cup_a_small]], {
        "int_food_001__takeout_cup_a_small_part"
    } },
    { [[base\items\interactive\food\int_food_001__takeout_cup_b_small]], {
        "int_food_001__takeout_cup_b_small_part"
    } },
    { [[base\items\interactive\food\int_food_001__takeout_cup_f_simple_empty]], {
        "int_food_001__takeout_cup_f_simple_empty_part"
    } },
    { [[base\items\interactive\food\soda_can_universal\appearances]], {
        "mesh_a", "mesh_b", "mesh_c", "mesh_d", "mesh_e"
    } },
    { [[base\items\interactive\food\soda_can_universal]], {
        "soda_can_universal"
    } },
    { [[base\items\interactive\furniture]], {
        "int_furniture_001__aquqrium_rock_b", "int_furniture_001__bean_bag_b", "int_furniture_001__entropy_table_a",
        "int_furniture_001__medical_cart_d", "int_furniture_001__poor_kitchen_furniture_a",
        "int_furniture_001__poor_kitchen_furniture_e", "int_furniture_001__poor_office_chair_b",
        "int_furniture_001__poor_residential_chair_c", "int_furniture_001__poor_utility_chair_d",
        "int_furniture_001__poor_utility_stool_a_low", "int_furniture_001__poor_utility_stool_b",
        "int_furniture_002__arasaka_estate_fireplace_a", "int_furniture_002__bar_counter_03_swing_door",
        "int_furniture_002__bar_lounge_chair_c", "int_furniture_002__bar_lounge_chair_d",
        "int_furniture_002__corpo_office_chair_a", "int_furniture_002__corpo_office_chair_b",
        "int_furniture_002__entropy_file_cabinet_a", "int_furniture_002__entropy_file_cabinet_a_01",
        "int_furniture_002__konpeki_safe_a", "int_furniture_002__lab_bed_a", "int_furniture_002__lab_bed_b",
        "int_furniture_002__museum_glass_cabinet_a", "int_furniture_002__neomilitary_single_bed_a",
        "int_furniture_002__netrunner_chair_voodoo_a", "int_furniture_002__netrunner_chair_voodoo_a_handcuffs",
        "int_furniture_002__onsen_locker_a", "int_furniture_002__poor_furniture_wardrobe_a",
        "int_furniture_002__poor_furniture_wardrobe_c", "int_furniture_002__poor_furniture_wardrobe_d",
        "int_furniture_002__poor_kitchen_furniture_g", "int_furniture_002__poor_office_chair_a",
        "int_furniture_002__poor_office_chair_c", "int_furniture_002__poor_office_chair_d",
        "int_furniture_002__poor_office_stool_b", "int_furniture_002__rich_asian_wardrobe_01_d",
        "int_furniture_002__rich_office_chair_a", "int_furniture_002__rich_office_chair_b"
    } },
    { [[base\items\interactive\furniture\int_furniture_001__aquqrium_rock_b]], {
        "int_furniture_001__aquqrium_rock_b_part"
    } },
    { [[base\items\interactive\furniture\int_furniture_001__bean_bag_b]], {
        "int_furniture_001__bean_bag_b_part"
    } },
    { [[base\items\interactive\furniture\int_furniture_001__entropy_office_desk_a_drawer_a]], {
        "int_furniture_001__entropy_office_desk_a_drawer_a_part"
    } },
    { [[base\items\interactive\furniture\int_furniture_001__entropy_table_a]], {
        "int_furniture_001__entropy_table_a_part"
    } },
    { [[base\items\interactive\furniture\int_furniture_001__medical_cart_d]], {
        "int_furniture_001__medical_cart_d_part"
    } },
    { [[base\items\interactive\furniture\int_furniture_001__poor_kitchen_furniture_a]], {
        "int_furniture_001__poor_kitchen_furniture_a_part"
    } },
    { [[base\items\interactive\furniture\int_furniture_001__poor_kitchen_furniture_e]], {
        "int_furniture_001__poor_kitchen_furniture_e_part"
    } },
    { [[base\items\interactive\furniture\int_furniture_001__poor_office_chair_b]], {
        "int_furniture_001__poor_office_chair_b_part"
    } },
    { [[base\items\interactive\furniture\int_furniture_001__poor_residential_chair_c]], {
        "int_furniture_001__poor_residential_chair_c_part"
    } },
    { [[base\items\interactive\furniture\int_furniture_001__poor_utility_chair_d]], {
        "int_furniture_001__poor_utility_chair_d_part"
    } },
    { [[base\items\interactive\furniture\int_furniture_001__poor_utility_stool_a_low]], {
        "int_furniture_001__poor_utility_stool_a_low_part"
    } },
    { [[base\items\interactive\furniture\int_furniture_001__poor_utility_stool_b]], {
        "int_furniture_001__poor_utility_stool_b_part"
    } },
    { [[base\items\interactive\garbage]], {
        "int_garbage_001__cardboard_homeless_sign_f", "int_garbage_001__corrugated_sheet_a",
        "int_garbage_002__dumpsters_regular_a", "int_garbage_002__garbage_bag_a",
        "int_garbage_002__trash_packaging_c_bottom", "int_garbage_002__trash_packaging_c_stack"
    } },
    { [[base\items\interactive\garbage\int_garbage_001__cardboard_homeless_sign_f]], {
        "int_garbage_001__cardboard_homeless_sign_f_part"
    } },
    { [[base\items\interactive\garbage\int_garbage_001__corrugated_sheet_a]], {
        "int_garbage_001__corrugated_sheet_a_part"
    } },
    { [[base\items\interactive\garbage\int_garbage_002__trash_packaging_c_bottom]], {
        "int_garbage_002__trash_packaging_c_bottom_part"
    } },
    { [[base\items\interactive\industrial]], {
        "int_industrial_001__car_creeper_a", "int_industrial_001__cattle_feeder_a_fence_a",
        "int_industrial_001__cattle_feeder_a_fence_b", "int_industrial_001__cattle_feeder_a_mask_a",
        "int_industrial_001__fire_extinguisher_a", "int_industrial_001__fire_extinguisher_b",
        "int_industrial_001__fire_extinguisher_c", "int_industrial_001__meat_machine_a_cart_a",
        "int_industrial_002__car_lift_a", "int_industrial_002__cattle_feeder",
        "int_industrial_002__crematorium_furnace_a", "int_industrial_002__forklift_a", "int_industrial_002__garage_b",
        "int_industrial_002__gas_pump_a", "int_industrial_002__meat_machine_a", "int_industrial_002__oil_rig_a",
        "int_industrial_002__receiver_a", "int_industrial_002__receiver_b", "int_industrial_002__robotic_arm",
        "int_industrial_002__robotic_arm_delamain", "int_industrial_002__scissors_lift_a",
        "int_industrial_002__trolley_cart"
    } },
    { [[base\items\interactive\industrial\int_industrial_001__car_creeper_a]], {
        "int_industrial_001__car_creeper_a_part"
    } },
    { [[base\items\interactive\industrial\int_industrial_001__cattle_feeder_a_fence_a]], {
        "int_industrial_001__cattle_feeder_a_fence_a_part"
    } },
    { [[base\items\interactive\industrial\int_industrial_001__cattle_feeder_a_fence_b]], {
        "int_industrial_001__cattle_feeder_a_fence_b_part"
    } },
    { [[base\items\interactive\industrial\int_industrial_001__cattle_feeder_a_mask_a]], {
        "int_industrial_001__cattle_feeder_a_mask_a_part"
    } },
    { [[base\items\interactive\industrial\int_industrial_001__fire_extinguisher_a]], {
        "int_industrial_001__fire_extinguisher_a_part"
    } },
    { [[base\items\interactive\industrial\int_industrial_001__fire_extinguisher_b]], {
        "int_industrial_001__fire_extinguisher_b_part"
    } },
    { [[base\items\interactive\industrial\int_industrial_001__fire_extinguisher_c]], {
        "int_industrial_001__fire_extinguisher_c_part"
    } },
    { [[base\items\interactive\industrial\int_industrial_001__meat_machine_a_cart_a]], {
        "int_industrial_001__meat_machine_a_cart_a_part"
    } },
    { [[base\items\interactive]], {
        "int_template_001__template"
    } },
    { [[base\items\interactive\lighting]], {
        "int_lighting_001__chinese_lantern_a", "int_lighting_001__chinese_lantern_b",
        "int_lighting_001__chinese_lantern_c", "int_lighting_001__disco_light_beam_a",
        "int_lighting_001__disco_light_beam_b", "int_lighting_001__disco_light_beam_c", "int_lighting_001__glow_stick",
        "int_lighting_002__spotlight_a", "int_lighting_002__surgery_lamp_large_a",
        "int_lighting_002__surgery_lamp_large_b"
    } },
    { [[base\items\interactive\lighting\int_lighting_001__chinese_lantern_a]], {
        "int_lighting_001__chinese_lantern_a_part"
    } },
    { [[base\items\interactive\lighting\int_lighting_001__chinese_lantern_b]], {
        "int_lighting_001__chinese_lantern_b_part"
    } },
    { [[base\items\interactive\lighting\int_lighting_001__chinese_lantern_c]], {
        "int_lighting_001__chinese_lantern_c_part"
    } },
    { [[base\items\interactive\lighting\int_lighting_001__disco_light_beam_a]], {
        "int_lighting_001__disco_light_beam_a_part"
    } },
    { [[base\items\interactive\lighting\int_lighting_001__disco_light_beam_b]], {
        "int_lighting_001__disco_light_beam_b_part"
    } },
    { [[base\items\interactive\lighting\int_lighting_001__disco_light_beam_c]], {
        "int_lighting_001__disco_light_beam_c_part"
    } },
    { [[base\items\interactive\lighting\int_lighting_001__glow_stick]], {
        "int_lighting_001__glow_stick_part", "int_lighting_001_glow_stick_maelstrom"
    } },
    { [[base\items\interactive\medical]], {
        "int_medical_001__bandages", "int_medical_001__disinfectant_spray", "int_medical_001__medicine_bottle",
        "int_medical_001__medkit_stuff_bottle_a", "int_medical_001__pill_container_a", "int_medical_001__scalpel",
        "int_medical_002__anaesthetic_gun", "int_medical_002__cyberware_container", "int_medical_002__defibrillator",
        "int_medical_002__defibrillator_02", "int_medical_002__infusion_bag", "int_medical_002__kiroshieye",
        "int_medical_002__scissors", "int_medical_002__syringe", "int_medical_002__trauma_pack",
        "int_medical_002__wheelchair"
    } },
    { [[base\items\interactive\medical\int_medical_001__bandages]], {
        "int_medical_001__bandages_part"
    } },
    { [[base\items\interactive\medical\int_medical_001__disinfectant_spray]], {
        "int_medical_001__disinfectant_spray_part"
    } },
    { [[base\items\interactive\medical\int_medical_001__medicine_bottle]], {
        "int_medical_001__medicine_bottle_part"
    } },
    { [[base\items\interactive\medical\int_medical_001__medkit_stuff_bottle_a]], {
        "int_medical_001__medkit_stuff_bottle_a_part"
    } },
    { [[base\items\interactive\medical\int_medical_001__scalpel]], {
        "int_medical_001__scalpel_part"
    } },
    { [[base\items\interactive\misc]], {
        "int_misc_001__acoustic_guitar_a", "int_misc_001__african_sculpture_small_a",
        "int_misc_001__african_sculpture_small_b", "int_misc_001__african_sculpture_small_c",
        "int_misc_001__african_sculpture_small_d", "int_misc_001__balalaika_a", "int_misc_001__bass_guitar_a",
        "int_misc_001__chinese_sculpture_small_c", "int_misc_001__conga_drum_a",
        "int_misc_001__drums_a_cymbal_ride_single_a", "int_misc_001__drums_a_double_a",
        "int_misc_001__drums_a_drum_bass_a", "int_misc_001__drums_a_drum_snare_a", "int_misc_001__drums_a_stick_a",
        "int_misc_001__drums_a_stool_a", "int_misc_001__drums_a_tom_tom", "int_misc_001__drums_a_tom_tom_floor_a",
        "int_misc_001__electric_guitar_a", "int_misc_001__electric_guitar_b", "int_misc_001__electric_guitar_c",
        "int_misc_001__electric_guitar_d", "int_misc_001__explosives_a", "int_misc_001__fire_axe_a",
        "int_misc_001__flare_a", "int_misc_001__flare_a_cap", "int_misc_001__flare_a_closed",
        "int_misc_001__guitar_pick", "int_misc_001__handcuffs_a_closed", "int_misc_001__handpan_drum_a",
        "int_misc_001__keyboard_table_d", "int_misc_001__menu_card_a", "int_misc_001__menu_card_b",
        "int_misc_001__menu_card_c", "int_misc_001__microphone_b", "int_misc_001__microphone_b_lite",
        "int_misc_001__money_a", "int_misc_001__newspaper_i_pile", "int_misc_001__newspaper_j_pile",
        "int_misc_001__newspaper_k_pile", "int_misc_001__paint_spray_c", "int_misc_001__pandeiro_a",
        "int_misc_001__piano_a_key_black", "int_misc_001__piano_a_key_white", "int_misc_001__tarot_card_deck_a",
        "int_misc_001__tarot_card_single_a", "int_misc_001__ticket_a_bus", "int_misc_001__usb_finger",
        "int_misc_001__vinyl_a", "int_misc_001__wind_turbine_a_spinner_a", "int_misc_001__wind_turbine_a_spinner_b",
        "int_misc_002__bubble_gum_a_baloon", "int_misc_002__bubble_gum_a_chewed", "int_misc_002__bubble_gum_a_popped",
        "int_misc_002__chinese_sculpture", "int_misc_002__dashi_carp", "int_misc_002__dashi_carp_b",
        "int_misc_002__dashi_dragon_a", "int_misc_002__dashi_dragon_middle_a", "int_misc_002__dashi_phoenix_a",
        "int_misc_002__drums_a_cymbal_crash_a", "int_misc_002__drums_a_cymbal_hi_hat_a",
        "int_misc_002__drums_a_cymbal_ride_a", "int_misc_002__funeral_item_a_necklace_a",
        "int_misc_002__funeral_item_a_necklace_b", "int_misc_002__guitar_strap_a", "int_misc_002__handcuffs_a",
        "int_misc_002__handcuffs_b", "int_misc_002__keyboard_a", "int_misc_002__keyboard_b",
        "int_misc_002__keyboard_table_c", "int_misc_002__konpeki_sculpture_ceiling_a",
        "int_misc_002__microphone_a_tall", "int_misc_002__newspaper_a_full", "int_misc_002__newspaper_b_full",
        "int_misc_002__newspaper_c_folded", "int_misc_002__newspaper_d_folded",
        "int_misc_002__newspaper_e_full_tabloid", "int_misc_002__newspaper_f_full_tabloid",
        "int_misc_002__newspaper_g_folded_tabloid", "int_misc_002__newspaper_h_folded_tabloid", "int_misc_002__piano_a",
        "int_misc_002__public_train_a", "int_misc_002__public_train_a_back", "int_misc_002__public_train_a_front",
        "int_misc_002__spike_strip_a", "int_misc_002__spike_strip_b", "int_misc_002__tarot_card_stack_a",
        "int_misc_002__wind_turbine_a"
    } },
    { [[base\items\interactive\misc\int_misc_001__acoustic_guitar_a]], {
        "int_misc_001__acoustic_guitar_a_part"
    } },
    { [[base\items\interactive\misc\int_misc_001__african_sculpture_small_a]], {
        "int_misc_001__african_sculpture_small_a_part"
    } },
    { [[base\items\interactive\misc\int_misc_001__african_sculpture_small_b]], {
        "int_misc_001__african_sculpture_small_b_part"
    } },
    { [[base\items\interactive\misc\int_misc_001__african_sculpture_small_c]], {
        "int_misc_001__african_sculpture_small_c_part"
    } },
    { [[base\items\interactive\misc\int_misc_001__african_sculpture_small_d]], {
        "int_misc_001__african_sculpture_small_d_part"
    } },
    { [[base\items\interactive\misc\int_misc_001__balalaika_a]], {
        "int_misc_001__balalaika_a_part"
    } },
    { [[base\items\interactive\misc\int_misc_001__bass_guitar_a]], {
        "int_misc_001__bass_guitar_a_part"
    } },
    { [[base\items\interactive\misc\int_misc_001__chinese_sculpture_small_c]], {
        "int_misc_001__chinese_sculpture_small_c_part"
    } },
    { [[base\items\interactive\misc\int_misc_001__conga_drum_a]], {
        "int_misc_001__conga_drum_a_part"
    } },
    { [[base\items\interactive\misc\int_misc_001__drums_a_cymbal_ride_single_a]], {
        "int_misc_001__drums_a_cymbal_ride_single_a_part"
    } },
    { [[base\items\interactive\misc\int_misc_001__drums_a_double_a]], {
        "int_misc_001__drums_a_double_a_part"
    } },
    { [[base\items\interactive\misc\int_misc_001__drums_a_drum_bass_a]], {
        "int_misc_001__drums_a_drum_bass_a_part"
    } },
    { [[base\items\interactive\misc\int_misc_001__drums_a_drum_snare_a]], {
        "int_misc_001__drums_a_drum_snare_a_part"
    } },
    { [[base\items\interactive\misc\int_misc_001__drums_a_stick_a]], {
        "int_misc_001__drums_a_stick_a_part"
    } },
    { [[base\items\interactive\misc\int_misc_001__drums_a_stool_a]], {
        "int_misc_001__drums_a_stool_a_part"
    } },
    { [[base\items\interactive\misc\int_misc_001__drums_a_tom_tom_floor_a]], {
        "int_misc_001__drums_a_tom_tom_floor_a_part"
    } },
    { [[base\items\interactive\misc\int_misc_001__electric_guitar_b]], {
        "int_misc_001__electric_guitar_b_part"
    } },
    { [[base\items\interactive\misc\int_misc_001__explosives_a]], {
        "int_misc_001__explosives_a_part"
    } },
    { [[base\items\interactive\misc\int_misc_001__fire_axe_a]], {
        "int_misc_001__fire_axe_a_part"
    } },
    { [[base\items\interactive\misc\int_misc_001__guitar_pick]], {
        "int_misc_001__guitar_pick_part"
    } },
    { [[base\items\interactive\misc\int_misc_001__handcuffs_a_closed]], {
        "int_misc_001__handcuffs_a_closed_part"
    } },
    { [[base\items\interactive\misc\int_misc_001__handpan_drum_a]], {
        "int_misc_001__handpan_drum_a_part"
    } },
    { [[base\items\interactive\misc\int_misc_001__keyboard_table_d]], {
        "int_misc_001__keyboard_table_d_part"
    } },
    { [[base\items\interactive\misc\int_misc_001__menu_card_a]], {
        "int_misc_001__menu_card_a_part"
    } },
    { [[base\items\interactive\misc\int_misc_001__menu_card_b]], {
        "int_misc_001__menu_card_b_part"
    } },
    { [[base\items\interactive\misc\int_misc_001__menu_card_c]], {
        "int_misc_001__menu_card_c_part"
    } },
    { [[base\items\interactive\misc\int_misc_001__microphone_b]], {
        "int_misc_001__microphone_b_part"
    } },
    { [[base\items\interactive\misc\int_misc_001__money_a]], {
        "int_misc_001__money_a_part"
    } },
    { [[base\items\interactive\misc\int_misc_001__newspaper_i_pile]], {
        "int_misc_001__newspaper_i_pile_part"
    } },
    { [[base\items\interactive\misc\int_misc_001__newspaper_j_pile]], {
        "int_misc_001__newspaper_j_pile_part"
    } },
    { [[base\items\interactive\misc\int_misc_001__newspaper_k_pile]], {
        "int_misc_001__newspaper_k_pile_part"
    } },
    { [[base\items\interactive\misc\int_misc_001__paint_spray_c]], {
        "int_misc_001__paint_spray_c_part"
    } },
    { [[base\items\interactive\misc\int_misc_001__pandeiro_a]], {
        "int_misc_001__pandeiro_a_part"
    } },
    { [[base\items\interactive\misc\int_misc_001__piano_a_key_black]], {
        "int_misc_001__piano_a_key_black_part"
    } },
    { [[base\items\interactive\misc\int_misc_001__piano_a_key_white]], {
        "int_misc_001__piano_a_key_white_part"
    } },
    { [[base\items\interactive\misc\int_misc_001__tarot_card_deck_a]], {
        "int_misc_001__tarot_card_deck_a_part"
    } },
    { [[base\items\interactive\misc\int_misc_001__tarot_card_single_a]], {
        "int_misc_001__tarot_card_single_a_part"
    } },
    { [[base\items\interactive\misc\int_misc_001__ticket_a_bus]], {
        "int_misc_001__ticket_a_bus_part"
    } },
    { [[base\items\interactive\misc\int_misc_001__vinyl_a]], {
        "int_misc_001__vinyl_a_part"
    } },
    { [[base\items\interactive\public_utility]], {
        "int_public_utility_001__ventilation_vent_hatch_a", "int_public_utility_001__wall_vent_01_b",
        "int_public_utility_002__ferris_wheel_a", "int_public_utility_002__outdoor_elevator_a",
        "int_public_utility_002__outdoor_elevator_b", "int_public_utility_002__outdoor_elevator_crane_a",
        "int_public_utility_002__road_barrier_a_poor", "int_public_utility_002__road_barrier_a_poor_small",
        "int_public_utility_002__weak_fence_a", "int_public_utility_002__wire_gate_02_b",
        "int_public_utility_002__wire_gate_02_b_broken"
    } },
    { [[base\items\interactive\public_utility\int_public_utility_001__ventilation_vent_hatch_a]], {
        "int_public_utility_001__ventilation_vent_hatch_a_part"
    } },
    { [[base\items\interactive\public_utility\int_public_utility_001__wall_vent_01_b]], {
        "int_public_utility_001__wall_vent_01_b_part"
    } },
    { [[base\items\interactive\public_utility\int_public_utility_002__blockade_mechanical_a]], {
        "int_public_utility_002__blockade_mechanical_a_part"
    } },
    { [[base\items\interactive\railtrack]], {
        "int_railtrack_001__railtrack_a_single_l800_switch_center_rotate_a",
        "int_railtrack_002__railtrack_a_single_l600_switch_end_rotate_b_chain"
    } },
    { [[base\items\interactive\recreation]], {
        "int_recreation_001__ball_a_basketball", "int_recreation_001__ball_b_billiard",
        "int_recreation_001__ball_b_billiard_14", "int_recreation_001__ball_b_billiard_8",
        "int_recreation_001__ball_b_billiard_9", "int_recreation_001__billiard_stick_a",
        "int_recreation_001__billiard_stick_a_broken_a", "int_recreation_001__billiard_stick_a_broken_b",
        "int_recreation_001__calumet_a", "int_recreation_001__cigar", "int_recreation_001__cigarette_i_stick",
        "int_recreation_001__cigarette_i_stick_new", "int_recreation_001__cricket_bat_a",
        "int_recreation_001__game_card_a", "int_recreation_001__game_card_j", "int_recreation_001__game_card_k",
        "int_recreation_001__game_card_pack", "int_recreation_001__game_card_q", "int_recreation_001__game_card_ten",
        "int_recreation_001__gym_weights_a_dumbbell_large", "int_recreation_001__gym_weights_b_dumbbell_small",
        "int_recreation_001__gym_weights_c_dumbbell_small", "int_recreation_001__hockey_stick",
        "int_recreation_001__metal_detector_a", "int_recreation_001__warri_board_a",
        "int_recreation_001__warri_board_a_stone_a", "int_recreation_001__wooden_dummy_a",
        "int_recreation_001__ziplock_drugs_a_powder_b", "int_recreation_002__gym_equipment_a_chest_press_a",
        "int_recreation_002__gym_equipment_a_leg_press_a", "int_recreation_002__gym_equipment_a_treadmill_a"
    } },
    { [[base\items\interactive\recreation\int_recreation_001__ball_a_basketball]], {
        "int_recreation_001__ball_a_basketball_part"
    } },
    { [[base\items\interactive\recreation\int_recreation_001__ball_b_billiard]], {
        "int_recreation_001__ball_b_billiard_part"
    } },
    { [[base\items\interactive\recreation\int_recreation_001__billiard_stick_a]], {
        "int_recreation_001__billiard_stick_a_part"
    } },
    { [[base\items\interactive\recreation\int_recreation_001__billiard_stick_a_broken_a]], {
        "int_recreation_001__billiard_stick_a_broken_a_part"
    } },
    { [[base\items\interactive\recreation\int_recreation_001__billiard_stick_a_broken_b]], {
        "int_recreation_001__billiard_stick_a_broken_b_part"
    } },
    { [[base\items\interactive\recreation\int_recreation_001__calumet_a]], {
        "int_recreation_001__calumet_a_part"
    } },
    { [[base\items\interactive\recreation\int_recreation_001__cigar]], {
        "int_recreation_001__cigar_part"
    } },
    { [[base\items\interactive\recreation\int_recreation_001__cigarette_h_stick]], {
        "int_recreation_001__cigarette_h_stick_part"
    } },
    { [[base\items\interactive\recreation\int_recreation_001__cigarette_i_stick]], {
        "int_recreation_001__cigarette_i_stick_part"
    } },
    { [[base\items\interactive\recreation\int_recreation_001__cricket_bat_a]], {
        "int_recreation_001__cricket_bat_a_part"
    } },
    { [[base\items\interactive\recreation\int_recreation_001__game_card_a]], {
        "int_recreation_001__game_card_a_part"
    } },
    { [[base\items\interactive\recreation\int_recreation_001__game_card_j]], {
        "int_recreation_001__game_card_j_part"
    } },
    { [[base\items\interactive\recreation\int_recreation_001__game_card_k]], {
        "int_recreation_001__game_card_k_part"
    } },
    { [[base\items\interactive\recreation\int_recreation_001__game_card_pack]], {
        "int_recreation_001__game_card_pack_part"
    } },
    { [[base\items\interactive\recreation\int_recreation_001__game_card_q]], {
        "int_recreation_001__game_card_q_part"
    } },
    { [[base\items\interactive\recreation\int_recreation_001__game_card_ten]], {
        "int_recreation_001__game_card_ten_part"
    } },
    { [[base\items\interactive\recreation\int_recreation_001__gym_weights_a_dumbbell_large]], {
        "int_recreation_001__gym_weights_a_dumbbell_large_part"
    } },
    { [[base\items\interactive\recreation\int_recreation_001__gym_weights_b_dumbbell_small]], {
        "int_recreation_001__gym_weights_b_dumbbell_small_part"
    } },
    { [[base\items\interactive\recreation\int_recreation_001__gym_weights_c_dumbbell_small]], {
        "int_recreation_001__gym_weights_c_dumbbell_small_part"
    } },
    { [[base\items\interactive\recreation\int_recreation_001__hockey_stick]], {
        "int_recreation_001__hockey_stick_part"
    } },
    { [[base\items\interactive\recreation\int_recreation_001__metal_detector_a]], {
        "int_recreation_001__metal_detector_a_part"
    } },
    { [[base\items\interactive\recreation\int_recreation_001__warri_board_a]], {
        "int_recreation_001__warri_board_a_part"
    } },
    { [[base\items\interactive\recreation\int_recreation_001__warri_board_a_stone_a]], {
        "int_recreation_001__warri_board_a_stone_a_part"
    } },
    { [[base\items\interactive\recreation\int_recreation_001__wooden_dummy_a]], {
        "int_recreation_001__wooden_dummy_a_part"
    } },
    { [[base\items\interactive\recreation\int_recreation_001__ziplock_drugs_a_powder_b]], {
        "int_recreation_001__ziplock_drugs_a_powder_b_part"
    } },
    { [[base\items\interactive\sanitation]], {
        "int_sanitation_001__cleaning_tool_a_broom_a", "int_sanitation_001__cleaning_tool_a_mop_a"
    } },
    { [[base\items\interactive\sanitation\int_sanitation_001__cleaning_tool_a_broom_a]], {
        "int_sanitation_001__cleaning_tool_a_broom_a_part"
    } },
    { [[base\items\interactive\sanitation\int_sanitation_001__cleaning_tool_a_mop_a]], {
        "int_sanitation_001__cleaning_tool_a_mop_a_part"
    } },
    { [[base\items\interactive\screens]], {
        "int_001__living_room_metal_screen_a", "int_002__transparent_screen_closed", "int_002__transparent_screen_open",
        "int_002__transparent_screen_stripes"
    } },
    { [[base\items\interactive\textiles]], {
        "int_textiles_001__cleaning_rag_d", "int_textiles_001__cleaning_rag_e",
        "int_textiles_002__industrial_curtain_b"
    } },
    { [[base\items\interactive\textiles\int_textiles_001__cleaning_rag_d]], {
        "int_textiles_001__cleaning_rag_d_part"
    } },
    { [[base\items\interactive\textiles\int_textiles_001__cleaning_rag_e]], {
        "int_textiles_001__cleaning_rag_e_part"
    } },
    { [[base\items\interactive\tools]], {
        "int_tools_001__cleaning_tool_electric_window_cleaner", "int_tools_001__cleaning_tool_leaf_blower_a",
        "int_tools_001__office_tool_l_pen", "int_tools_001__rake_a", "int_tools_001__workshop_tool_a_wrench",
        "int_tools_001__workshop_tool_angle_polisher", "int_tools_001__workshop_tool_c_screwdriver",
        "int_tools_001__workshop_tool_d_screwdriver", "int_tools_001__workshop_tool_driller",
        "int_tools_001__workshop_tool_driller_lite", "int_tools_001__workshop_tool_e_screwdriver",
        "int_tools_001__workshop_tool_f_spark_plug", "int_tools_001__workshop_tool_o_saw",
        "int_tools_001__workshop_tool_p_clamp", "int_tools_001__workshop_tool_pruning_scissors_a",
        "int_tools_001__workshop_tool_r_hammer", "int_tools_001__workshop_tool_s_shears",
        "int_tools_001__workshop_tool_shovel_a", "int_tools_001__workshop_tool_t_cutter",
        "int_tools_001__workshop_tool_welder_clip", "int_tools_002__workshop_tool_angle_polisher",
        "int_tools_002__workshop_tool_b_wrench", "int_tools_002__workshop_tool_g_pliers",
        "int_tools_002__workshop_tool_h_cutter", "int_tools_002__workshop_tool_i_cutter",
        "int_tools_002__workshop_tool_j_cutter", "int_tools_002__workshop_tool_k_cutter",
        "int_tools_002__workshop_tool_l_cutter", "int_tools_002__workshop_tool_m_cutter",
        "int_tools_002__workshop_tool_n_saw", "int_tools_002__workshop_tool_q_clamp",
        "int_tools_002__workshop_tool_s_shears", "int_tools_002__workshop_tool_welder"
    } },
    { [[base\items\interactive\tools\int_tools_001__cleaning_tool_electric_window_cleaner]], {
        "int_tools_001__cleaning_tool_electric_window_cleaner_part"
    } },
    { [[base\items\interactive\tools\int_tools_001__cleaning_tool_leaf_blower_a]], {
        "int_tools_001__cleaning_tool_leaf_blower_a_part"
    } },
    { [[base\items\interactive\tools\int_tools_001__office_tool_l_pen]], {
        "int_tools_001__office_tool_l_pen_part"
    } },
    { [[base\items\interactive\tools\int_tools_001__rake_a]], {
        "int_tools_001__rake_a_part"
    } },
    { [[base\items\interactive\tools\int_tools_001__workshop_tool_a_wrench]], {
        "int_tools_001__workshop_tool_a_wrench_part"
    } },
    { [[base\items\interactive\tools\int_tools_001__workshop_tool_angle_polisher]], {
        "int_tools_001__workshop_tool_angle_polisher_part"
    } },
    { [[base\items\interactive\tools\int_tools_001__workshop_tool_c_screwdriver]], {
        "int_tools_001__workshop_tool_c_screwdriver_part"
    } },
    { [[base\items\interactive\tools\int_tools_001__workshop_tool_d_screwdriver]], {
        "int_tools_001__workshop_tool_d_screwdriver_part"
    } },
    { [[base\items\interactive\tools\int_tools_001__workshop_tool_driller]], {
        "int_tools_001__workshop_tool_driller_part"
    } },
    { [[base\items\interactive\tools\int_tools_001__workshop_tool_e_screwdriver]], {
        "int_tools_001__workshop_tool_e_screwdriver_part"
    } },
    { [[base\items\interactive\tools\int_tools_001__workshop_tool_f_spark_plug]], {
        "int_tools_001__workshop_tool_f_spark_plug_part"
    } },
    { [[base\items\interactive\tools\int_tools_001__workshop_tool_o_saw]], {
        "int_tools_001__workshop_tool_o_saw_part"
    } },
    { [[base\items\interactive\tools\int_tools_001__workshop_tool_p_clamp]], {
        "int_tools_001__workshop_tool_p_clamp_part"
    } },
    { [[base\items\interactive\tools\int_tools_001__workshop_tool_pruning_scissors_a]], {
        "int_tools_001__workshop_tool_pruning_scissors_a_part"
    } },
    { [[base\items\interactive\tools\int_tools_001__workshop_tool_r_hammer]], {
        "int_tools_001__workshop_tool_r_hammer_part"
    } },
    { [[base\items\interactive\tools\int_tools_001__workshop_tool_s_shears]], {
        "int_tools_001__workshop_tool_s_shears_part"
    } },
    { [[base\items\interactive\tools\int_tools_001__workshop_tool_shovel_a]], {
        "int_tools_001__workshop_tool_shovel_a_part"
    } },
    { [[base\items\interactive\tools\int_tools_001__workshop_tool_t_cutter]], {
        "int_tools_001__workshop_tool_t_cutter_part"
    } },
    { [[base\items\interactive\toys]], {
        "int_toys_001__broken_arm", "int_toys_001__totem_pole_toy", "int_toys_001__toy_cube_colors_a",
        "int_toys_001__toy_cube_samurai_b", "int_toys_002__broken_arm", "int_toys_002__toy_cube_colors_a",
        "int_toys_002__toy_cube_samurai_b", "int_toys_002__toy_gun_a"
    } },
    { [[base\items\interactive\toys\int_toys_001__broken_arm]], {
        "int_toys_001__broken_arm_part"
    } },
    { [[base\items\interactive\toys\int_toys_001__totem_pole_toy]], {
        "int_toys_001__totem_pole_toy_part"
    } },
    { [[base\items\interactive\toys\int_toys_001__toy_cube_colors_a]], {
        "int_toys_001__toy_cube_colors_a_part"
    } },
    { [[base\items\interactive\toys\int_toys_001__toy_cube_samurai_b]], {
        "int_toys_001__toy_cube_samurai_b_part"
    } },
    { [[base\items\interactive\unique]], {
        "int_unique_001__sq030_old_camera_a"
    } },
    { [[base\items\interactive\unique\int_unique_001__sq030_old_camera_a]], {
        "int_unique_001__sq030_old_camera_a_part"
    } },
    { [[base\items\interactive\vehicles]], {
        "int_electronics_002__v_standard2_thorton_galena__ext01_engine_cables",
        "int_vehicles_002__thorton_galena_mirror"
    } },
    { [[base\items\interactive\weapons]], {
        "int_weapons_002__constitutional_liberty__base1", "int_weapons_002__constitutional_liberty__mag_std",
        "w_2020_handgun_armbreaker_cs", "w_2020_handgun_vindicator_cs", "w_2020_handgun_vindicator_ow",
        "w_2020_shotgun_blunderbuss_cs", "w_2077_smart_rifle_raven_cs", "w_2077_smart_rifle_raven_trauma_cs",
        "w_2077_smart_shotgun_rhino", "w_2077_tech_rifle_megatron_cs", "w_explosives_001__frag_grenade_01_cs",
        "w_power_street_rifle_12301_cs", "w_power_street_rifle_12301_strapped", "w_special_heavy_railgun_cs"
    } },
    { [[base\items\interactive\windows]], {
        "int_ent_apartment_a_window_blades_a", "int_ent_apartment_a_window_blades_b",
        "int_window_001__industrial_shutter_a", "int_window_002__industrial_shutter_b"
    } },
    { [[base\items\light_crowd_items]], {
        "acoustic_guitar_a", "angle_polisher", "apparel_lighter_a", "bottle_i_beer_small", "burger_half_large",
        "cardboard_homeless_sign_f", "ch_sniffing_drugs_001", "chopsticks", "cigar", "cleaning_rag_d",
        "cleaning_tool_electric_window_cleaner", "cyberjaw", "delivery_crate_d", "drug_inhaler", "electric_guitar_b",
        "electric_guitar_d", "end_of_world_sign_a_on_stick", "flare", "fries_cone", "fryer", "game_card_pack",
        "glass_c_empty", "glass_f_whiskey", "glass_f_whisky_empty", "gym_weights_a_dumbbell_large",
        "gym_weights_b_dumbbell_small", "gym_weights_c_dumbbell_small", "handcuffs_a", "handcuffs_a_closed",
        "handpan_drum", "int_apparel_002__h0_001_ma_specs__silverhand", "int_apparel_002__umbrella_small",
        "int_containers_001__medicine_bottle_e", "int_dining_accessories_001__glass_e_champagne",
        "int_dining_accessories_001__kitchen_utensil_b", "int_electronics_001__rc_controller_a",
        "int_food_001__asian_street_food_f_a", "int_food_001__drink_bottle_m_whiskey_no_cap",
        "int_food_001__mixed_fast_food_i_hotdog_half", "int_misc_001__electric_guitar_a", "int_misc_001__guitar_pick",
        "int_misc_001__paint_spray_c", "int_public_utility_001__wall_vent_01_b", "int_recreation_001__game_card_a",
        "int_recreation_001__warri_board_a_stone_a", "int_recreation_001__ziplock_drugs_a_powder_b",
        "int_tools_001__workshop_tool_t_cutter", "int_tools_001__workshop_tool_welder_clip",
        "int_tools_002__workshop_tool_l_cutter", "kitchen_tray_a", "kitchen_tray_lizzies", "kitchen_utensil_c",
        "makeup_a_eyeliner", "marketing_credit_chip", "metal_detector", "military_grade_laptop_a",
        "mixed_fast_food_e_burger_half", "mixed_fast_food_fry", "mop", "office_tool_l_pen", "organic_meal_j_takeout",
        "pill_a", "pizza_box", "pizza_box_stack", "pizza_slice", "pocket_mirror", "poor_cutlery_b_fork",
        "poor_cutlery_c_knife", "rake", "sniffing_drugs_001", "synthetic_meat_can_a", "synthetic_meat_can_a_open",
        "syringe", "tablet_a_entropy", "tablet_b_kitsch", "tablet_c_neo_military", "tablet_d_neo_kitsch",
        "tableware_entropy_a_mug_a", "takeout_cup_a_small", "takeout_cup_f_simple_empty", "tool_d_screwdriver",
        "tool_e_screwdriver", "vinyl_a", "vodka_glass", "workshop_tool_n_saw"
    } },
    { [[base\items\light_crowd_items\locomotion]], {
        "beer_bottle_01", "beer_bottle_02", "beer_bottle_03", "beer_bottle_04", "bucket", "cellphone", "cigarette",
        "crate", "duffel_bag", "head_bucket", "kitchen_tray", "laptop_bag", "purse", "tablet", "talking_cellphone",
        "umbrella"
    } },
    { [[base\prefabs\buildings\megabuilding\geo\interior\apartments\vs_apartment]], {
        "vending_machine_black", "vending_machine_blue", "vending_machine_lime", "vending_machine_pink",
        "vending_machine_white"
    } },
    { [[base\prefabs\devices\disposal\appearances]], {
        "disposal_bush_base", "disposal_bush_hedge_3m_fall", "disposal_bush_ramon", "disposal_bush_sagebrush_big_a",
        "disposal_bush_yucca_cluster"
    } },
    { [[base\prefabs\devices\prevention_system]], {
        "prevention_area"
    } },
    { [[base\prefabs\environment\architecture\city_center\corporate_plaza\cct_cpz_roundabout_a]], {
        "flying_plaza_fish_v1", "plaza_spotlight_beams"
    } },
    { [[base\prefabs\environment\architecture\watson\north_harbor\meat_factory\_destruction\garage]], {
        "garage_glass_window_aa_dst", "garage_glass_window_ab_dst", "garage_glass_window_ac_dst",
        "garage_glass_window_ad_dst", "garage_glass_window_ae_dst", "garage_roof_window_aa_dst",
        "garage_roof_window_ab_dst", "garage_roof_window_ac_dst", "garage_roof_window_ad_dst",
        "garage_roof_window_ae_dst"
    } },
    { [[base\prefabs\environment\architecture\watson\north_harbor\meat_factory\_destruction\lab_room]], {
        "lab_room_glass_aa_dst", "lab_room_glass_ab_dst", "lab_room_glass_ac_dst", "lab_room_glass_ac_dst_b",
        "lab_room_glass_ad_dst"
    } },
    { [[base\prefabs\environment\architecture\watson\north_harbor\meat_factory]], {
        "meat_factory_pillar_wall_aa_dst", "meat_factory_pillar_wall_ab_dst", "meat_factory_pillar_wall_ac_dst",
        "meat_factory_pillar_wall_ad_dst"
    } },
    { [[base\prefabs\environment\decoration\_decoration_set\adverts\glen]], {
        "hangout_commercials_long_gle", "hangout_commercials_short_gle"
    } },
    { [[base\prefabs\environment\decoration\_decoration_set\adverts\japan_town]], {
        "hangout_commercials_short_jt"
    } },
    { [[base\prefabs\environment\decoration\_decoration_set\adverts\kabuki]], {
        "hangout_commercials_short_kab"
    } },
    { [[base\prefabs\environment\decoration\_decoration_set\adverts\vista_del_rey]], {
        "hangout_commercials_short_vdr"
    } },
    { [[base\prefabs\environment\decoration\_decoration_set\building_deco\kabuki]], {
        "decoset_kabuki_market_advert", "decoset_kabuki_market_advert_base", "decoset_kabuki_market_advert_small",
        "decoset_kabuki_market_advert_small_red", "decoset_kabuki_market_advert_small_v2",
        "decoset_kabuki_market_advert_small_v2_slow", "decoset_kabuki_market_advert_small_v3", "wat_kab_market_fish"
    } },
    { [[base\prefabs\environment\decoration\_decoration_set\building_deco\pipes_and_vents]], {
        "decoset_big_pump_cc"
    } },
    { [[base\prefabs\environment\decoration\_decoration_set\planter_small]], {
        "decoset_planter_c_short_holo", "decoset_planter_c_short_holo2", "decoset_planter_c_short_holo3"
    } },
    { [[base\prefabs\environment\decoration\advertising\hologram]], {
        "hologram_arasaka_logo_spinning"
    } },
    { [[base\prefabs\environment\decoration\advertising\signage\neon_japanese_text]], {
        "neon_karaoke_small_text_ball"
    } },
    { [[base\prefabs\environment\decoration\containers\cargo\stack_of_crates]], {
        "stack_of_crates_a"
    } },
    { [[base\prefabs\environment\decoration\public_utility\elevator\common_elevator\appearances]], {
        "common_elevator_a_1_enterance", "common_elevator_a_1_enterance_1_window",
        "common_elevator_a_1_enterance_3_window", "common_elevator_a_1_enterance_3_window_hatch",
        "common_elevator_a_2_enterance", "common_elevator_a_2_enterance_q303", "common_elevator_a_2_haven",
        "sts_1_common_elevator_a_1_enterance"
    } },
    { [[base\prefabs\environment\decoration\public_utility\elevator\elevator_neomilitary\appearances]], {
        "neomilitary_elevator_a_1_entrance", "neomilitary_elevator_a_2_entrances_no_doors"
    } },
    { [[base\prefabs\environment\decoration\public_utility\vents\tunnel_jet_fan]], {
        "tunnel_jet_fan_a"
    } },
    { [[base\prefabs\environment\decoration\public_utility\vents\tunnel_jet_fan_entropism]], {
        "tunnel_jet_fan_entropism_fan"
    } },
    { [[base\prefabs\environment\decoration\public_utility\vents\tunnel_jet_fan_militarism]], {
        "tunnel_jet_fan_militarism_b", "tunnel_jet_fan_militarism_b_small"
    } },
    { [[base\prefabs\environment\decoration\public_utility\vents\ventilation_rooftop_large_01]], {
        "ventilation_rooftop_large_01_c_addon_big_fan_a_spinning",
        "ventilation_rooftop_large_01_c_addon_big_fan_a_spinning_big", "ventilation_rooftop_large_01_c_addon_fan_a",
        "ventilation_rooftop_large_01_c_addon_fan_a_spinning"
    } },
    { [[base\prefabs\environment\decoration\public_utility\vents\ventilation_rooftop_large_03]], {
        "ventilation_rooftop_large_03_a_fan", "ventilation_rooftop_large_03_d_fan_small"
    } },
    { [[base\prefabs\environment\decorations\industrial\_destruction\factory_container]], {
        "factory_container_a_dst"
    } },
    { [[base\prefabs\environment\decorations\misc\_destruction\hanging_lab_vial]], {
        "hanging_lab_vial_a_dst", "hanging_lab_vial_c_dst"
    } },
    { [[base\prefabs\environment\decorations\unique\quest\main_quest\q003]], {
        "q003_meat_factory_office_cable_a", "q003_meat_factory_office_cable_b", "q003_meat_factory_office_cable_c"
    } },
    { [[base\prefabs\environment\street\common]], {
        "hangout_commercials_long", "hangout_commercials_long_ch", "hangout_commercials_short",
        "hangout_commercials_short_vdr"
    } },
    { [[base\prefabs\environment\street\tool\decoration\devices\city_center_customs]], {
        "cc_hangout_commercials_short"
    } },
    { [[base\prefabs\gameplay\exploration\debug_shapes]], {
        "charged_jump_400cm", "charged_jump_600cm", "charged_jump_800cm", "climb_110cm", "climb_200cm", "climb_300cm",
        "climb_400cm", "jump_down", "jump_mid", "jump_up", "vault_100cm", "vault_100cm_combat",
        "vault_100cm_sprint_combat_onedir", "vault_10cm", "vault_10cm_combat", "vault_40cm", "vault_40cm_combat",
        "vault_40cm_sprint_combat_onedir"
    } },
    { [[base\prefabs\quests\q003\environment\factory_lab_explosion]], {
        "ventilation_fan_3m_propeller_front_decal"
    } },
    { [[base\prefabs\quests\q003\environment]], {
        "street_lamp_northside_tunelmalestrom_reddish"
    } },
    { [[base\prefabs\sound\destructible_props]], {
        "audio_entity", "audio_entity_occlusion", "q001_00cc_boss_dst_cinderblock_wall_projected_debris"
    } },
    { [[base\static\base\gameplay\devices]], {
        "device_base_static"
    } },
    { [[base\static\base\gameplay\devices\doors\base]], {
        "doorbase_static", "workspot_single_hinged_door_static", "workspotsdoubledoor_static",
        "workspotssingledoor_static"
    } },
    { [[base\static\base\gameplay\devices\doors\double_door\appearances]], {
        "custom_konpeki_glass_static", "entropy_a_static", "entropy_c_baremetal_static", "entropy_c_static",
        "entropy_h_static", "entropy_j_static", "entropy_j_v2_static", "entropy_k_frosted_static", "entropy_k_static",
        "entropy_k_v2_static", "glass_static", "kitsch_e_static", "kitsch_f_static", "kitsch_g_static",
        "neokitsch_l_static", "neokitsch_m_static", "neomilitary_k_static", "neomilitary_n_dirty_static",
        "neomilitary_n_marble_static", "neomilitary_n_static", "neomilitary_n_v2_marble_static",
        "neomilitary_n_v2_static", "swinging_a_static", "swinging_b_static", "swinging_e_frosted_static",
        "swinging_e_static", "swinging_f_static"
    } },
    { [[base\static\base\gameplay\devices\doors\double_door\appearances\deformable]], {
        "entropy_deformable_a_static", "entropy_deformable_c_baremetal_static", "entropy_deformable_c_static",
        "entropy_deformable_h_static", "entropy_deformable_j_static", "entropy_deformable_j_v2_static",
        "entropy_deformable_k_static", "entropy_deformable_k_v2_static", "kitsch_deformable_e_static",
        "kitsch_deformable_f_static", "kitsch_deformable_g_static", "neokitsch_deformable_l_static",
        "neokitsch_deformable_m_static", "neomilitary_deformable_k_static", "neomilitary_deformable_n_static",
        "neomilitary_deformable_n_v2_static"
    } },
    { [[base\static\base\gameplay\devices\doors\final]], {
        "double_door_deformable_static", "double_door_hinged_static", "double_door_static",
        "single_door_deformable_static", "single_door_hinged_static", "single_door_static", "single_door_techie_static"
    } },
    { [[base\static\base\gameplay\devices\doors\single_door\appearances\deformable]], {
        "entropy_deformable_a_static", "entropy_deformable_c_baremetal_static", "entropy_deformable_c_static",
        "entropy_deformable_h_static", "entropy_deformable_j_static", "entropy_deformable_j_v2_static",
        "entropy_deformable_k_static", "entropy_deformable_k_v2_static", "kitsch_deformable_e_static",
        "kitsch_deformable_f_static", "kitsch_deformable_g_static", "neokitsch_deformable_l_static",
        "neokitsch_deformable_m_static", "neomilitary_deformable_k_frameless_static", "neomilitary_deformable_k_static",
        "neomilitary_deformable_n_frameless_static", "neomilitary_deformable_n_v2_static"
    } },
    { [[base\static\base\gameplay\devices\doors\single_door\appearances]], {
        "entropy_a_frameless_static", "entropy_a_mirror_fake_static", "entropy_a_mirror_real_static",
        "entropy_a_static", "entropy_c_102_static", "entropy_c_206_static", "entropy_c_bar_static",
        "entropy_c_baremetal_frameless_static", "entropy_c_baremetal_rusty_static", "entropy_c_baremetal_static",
        "entropy_c_static", "entropy_h_1237_static", "entropy_h_1238_static", "entropy_h_1241_static",
        "entropy_h_static", "entropy_j_static", "entropy_j_v2_static", "entropy_k_frosted_static", "entropy_k_static",
        "entropy_k_v2_static", "glass_grey_static", "glass_static", "glass_steel_static", "glass_white_static",
        "hinged_a_static", "hinged_c_static", "hinged_d_static", "hinged_e_frosted_static", "hinged_e_static",
        "hinged_f_static", "hinged_g_static", "hinged_h_static", "kitsch_e_static", "kitsch_f_static",
        "kitsch_g_frameless_static", "kitsch_g_outerframe_screen_static", "kitsch_g_outerframe_static",
        "kitsch_g_static", "kitsch_h_static", "neokitsch_l_static", "neokitsch_m_static",
        "neomilitary_k_frameless_static", "neomilitary_k_static", "neomilitary_n_dirty_static",
        "neomilitary_n_frameless_static", "neomilitary_n_marble_static", "neomilitary_n_static",
        "neomilitary_n_v2_static", "q005_motel_static", "sq006_hidden_static", "trailerhouse_static",
        "v_secret_room_static"
    } },
    { [[base\static\base\gameplay\devices\doors\single_door\appearances\techie]], {
        "entropy_a_static", "entropy_c_baremetal_static", "entropy_c_static", "entropy_h_static", "entropy_j_static",
        "entropy_j_v2_static", "entropy_k_static", "entropy_k_v2_static", "kitsch_e_static", "kitsch_f_static",
        "kitsch_g_static", "neokitsch_l_static", "neokitsch_m_static", "neomilitary_k_frameless_static",
        "neomilitary_k_static", "neomilitary_n_frameless_static", "neomilitary_n_static", "neomilitary_n_v2_static"
    } },
    { [[ep1\environment\decoration\advertising\holograms\spaceport]], {
        "mars_hologram", "moon_hologram"
    } },
    { [[ep1\environment\decoration\construction\power_generator]], {
        "construction_lamp", "construction_lamp_we_ep1_17"
    } },
    { [[ep1\environment\decoration\lighting\street\street_lamp\destruction]], {
        "street_lamp_cz_double_dst", "street_lamp_cz_double_l", "street_lamp_cz_double_off", "street_lamp_cz_double_r",
        "street_lamp_cz_dst", "street_lamp_cz_off"
    } },
    { [[ep1\environment\decoration\unique\cynosure\light_box_entities]], {
        "light_box_a_admin_generator", "light_box_a_administration", "light_box_a_bridge_control",
        "light_box_a_command", "light_box_a_coolant", "light_box_a_core_control", "light_box_a_cynosure",
        "light_box_a_cynosure_laboratories", "light_box_a_data_analysis", "light_box_a_datafort",
        "light_box_a_engineering", "light_box_a_engineering_and_storage", "light_box_a_generator",
        "light_box_a_quarters", "light_box_a_repairbay_storage", "light_box_a_security",
        "light_box_a_single_neural_connection", "light_box_a_single_neural_control", "light_box_a_single_observatory",
        "light_box_a_storage", "light_box_a_storage_quarters", "light_box_a_template", "light_box_a_thermal_control",
        "light_box_b_administration", "light_box_b_bridge_control", "light_box_b_command", "light_box_b_coolant",
        "light_box_b_datafort", "light_box_b_engineering", "light_box_b_experimental_prototyping",
        "light_box_b_generator", "light_box_b_noentry", "light_box_b_quarters", "light_box_b_storage",
        "light_box_b_template", "light_box_no_access_larg"
    } },
    { [[ep1\environment\decoration\unique\quest\q307\hospital_iv]], {
        "hospital_iv_pump"
    } },
    { [[ep1\gameplay\devices\activated\distraction]], {
        "activated_distraction_industrial_arm"
    } },
    { [[ep1\gameplay\devices\activated\traps]], {
        "laser_trip_mine_med_v2", "magnet_device"
    } },
    { [[ep1\gameplay\devices\cross\appearances]], {
        "cross_base_appearance", "cross_flicker_appearance"
    } },
    { [[ep1\gameplay\devices\custom\appearances]], {
        "q302_numeric_display_prototype", "q303_server_node", "q303_server_node_prototype"
    } },
    { [[ep1\gameplay\devices\custom]], {
        "outerbunker_door_ver1", "q301_shuttle_door", "q302_numeric_display", "q303_nighthawks_door",
        "q303_server_node", "q306_spaceport_door"
    } },
    { [[ep1\gameplay\devices\distractors]], {
        "lightning_cross"
    } },
    { [[ep1\gameplay\devices\doors\appearances\double_door_slow]], {
        "entropy_c_baremetal", "entropy_k", "neomilitary_k", "neomilitary_n", "neomilitary_n_marble",
        "neomilitary_n_v2_marble"
    } },
    { [[ep1\gameplay\devices\doors\appearances]], {
        "sf1_single_door", "sf1_single_door_back"
    } },
    { [[ep1\gameplay\devices\doors\appearances\single_door_slow]], {
        "entropy_c_baremetal", "glass", "neomilitary_k", "neomilitary_n", "neomilitary_n_frameless",
        "neomilitary_n_marble"
    } },
    { [[ep1\gameplay\devices\doors]], {
        "double_door", "double_door_slow", "single_door", "single_door_slow", "single_door_v2"
    } },
    { [[ep1\gameplay\devices\doors\gates\appearances]], {
        "ep1_shutter_base", "moth_bar_shutter_corner_left_h250", "moth_bar_shutter_corner_right_h250",
        "moth_bar_shutter_w300_h250", "moth_bar_shutter_w500_h250", "moth_bar_shutter_w550_h250",
        "moth_bar_shutter_w600_h250", "muamar_parking_sliding_door"
    } },
    { [[ep1\gameplay\devices\doors\gates]], {
        "ep1_shutter_corner_left_h250", "ep1_shutter_corner_right_h250", "ep1_shutter_w300_h250",
        "ep1_shutter_w500_h250", "ep1_shutter_w550_h250", "ep1_shutter_w600_h250", "gate_01", "metal_sliding_gate_f"
    } },
    { [[ep1\gameplay\devices\drop_points]], {
        "ep1_drop_point"
    } },
    { [[ep1\gameplay\devices\elevators\construction_elevator]], {
        "construction_elevator"
    } },
    { [[ep1\gameplay\devices\elevators\industrial_elevator]], {
        "industrial_lift_1"
    } },
    { [[ep1\gameplay\devices\elevators\platform_device\appearances]], {
        "platform_default_app", "platform_q303_garage", "platform_q303_garage_van", "platform_q303_lizz",
        "platform_undergound_crane_platform", "platform_underground_belly", "platform_underground_crane",
        "platform_underground_crane_frame", "platform_underground_frame", "platform_underground_parking",
        "platform_underground_parking_q301_lit", "platform_underground_platform"
    } },
    { [[ep1\gameplay\devices\elevators\platform_device]], {
        "platform_device_base"
    } },
    { [[ep1\gameplay\devices\elevators\q303_sapphire_building_elevator]], {
        "q303_sapphire_building_elevator"
    } },
    { [[ep1\gameplay\devices\fast_travel\appearances]], {
        "ep1_data_term_b_kitsch_dog_town"
    } },
    { [[ep1\gameplay\devices\fast_travel]], {
        "ep1_data_term_1"
    } },
    { [[ep1\gameplay\devices\furnace]], {
        "furnace_ep1", "furnace_ep1_base"
    } },
    { [[ep1\gameplay\devices\holograms\appearances]], {
        "dino_mosasaurus", "dino_trex_a", "dino_trex_b", "dino_trex_both"
    } },
    { [[ep1\gameplay\devices\holograms]], {
        "hologram_dino"
    } },
    { [[ep1\gameplay\devices\home_appliances\tv_sets]], {
        "tv_01"
    } },
    { [[ep1\gameplay\devices\ladder\appearances]], {
        "1760cm_general"
    } },
    { [[ep1\gameplay\devices\ladder]], {
        "ladder_1760cm"
    } },
    { [[ep1\gameplay\devices\lighting\industrial\spotlight]], {
        "spotlight_blinking", "spotlight_maelstrom"
    } },
    { [[ep1\gameplay\devices\lighting\residential\corridor_light]], {
        "corridor_light_a", "corridor_light_b_small", "corridor_light_c"
    } },
    { [[ep1\gameplay\devices\masters\access_points]], {
        "accesspoint"
    } },
    { [[ep1\gameplay\devices\masters\computers\appearances]], {
        "computer_appearance_bunker_16x9", "computer_appearance_bunker_16x9_mails",
        "computer_appearance_bunker_16x9_monitor_room", "computer_appearance_oa", "computer_appearance_oa2",
        "computer_appearance_oa2_b", "computer_appearance_oa2_c", "computer_appearance_oa2_d",
        "computer_appearance_oa_b", "computer_appearance_oa_c", "computer_appearance_oa_d", "laptop_appearance_ep1"
    } },
    { [[ep1\gameplay\devices\masters\computers]], {
        "bunker_computer", "bunker_laptop", "computer_bunker", "computer_oa"
    } },
    { [[ep1\gameplay\devices\masters\fusebox]], {
        "generator"
    } },
    { [[ep1\gameplay\devices\movable\appearances]], {
        "caliente_shelf"
    } },
    { [[ep1\gameplay\devices\movable]], {
        "movable_device_metal_sheet", "movable_device_rack"
    } },
    { [[ep1\gameplay\devices\palladia_center_billboard]], {
        "palladia_center_billboard", "palladia_center_billboard_alert_01", "palladia_center_billboard_alert_02",
        "palladia_center_billboard_alert_03", "palladia_center_billboard_bennett", "palladia_center_billboard_death",
        "palladia_center_billboard_jago", "palladia_center_billboard_kurt"
    } },
    { [[ep1\gameplay\devices\perks\appearances]], {
        "perk_core_device_appearance", "perk_device_appearance", "perk_device_dirty_appearance"
    } },
    { [[ep1\gameplay\devices\perks]], {
        "perkcore", "perkpowerup"
    } },
    { [[ep1\gameplay\devices\robotic_arms\appearances]], {
        "robotic_arms"
    } },
    { [[ep1\gameplay\devices\robotic_arms]], {
        "robotic_arms"
    } },
    { [[ep1\gameplay\devices\security_systems\security_turret\special]], {
        "turret_chopper_attach"
    } },
    { [[ep1\gameplay\devices\sniper_nest]], {
        "sniper_nest"
    } },
    { [[ep1\gameplay\items\equipment\face]], {
        "player_face_item_ep1"
    } },
    { [[ep1\gameplay\items\equipment\feet]], {
        "player_feet_item_ep1"
    } },
    { [[ep1\gameplay\items\equipment\hat]], {
        "player_head_item_ep1"
    } },
    { [[ep1\gameplay\items\equipment\legs]], {
        "player_legs_item_ep1"
    } },
    { [[ep1\gameplay\items\equipment\outfit]], {
        "player_outfit_item_ep1"
    } },
    { [[ep1\gameplay\items\equipment\torso]], {
        "player_inner_torso_item_ep1", "player_outer_torso_item_ep1"
    } },
    { [[ep1\gameplay\loot\containers\bodies]], {
        "ep1_ma_corpse_container", "ep1_mb_corpse_container", "ep1_mba_corpse_container", "ep1_mf_corpse_container",
        "ep1_wa_corpse_container", "ep1_wba_corpse_container"
    } },
    { [[ep1\gameplay\loot\containers\ow_containers]], {
        "broken_octant_vb_drone"
    } },
    { [[ep1\items\interactive\architecture]], {
        "int_pitch_crane_a", "int_pitch_crane_b", "int_pitch_crane_b_top"
    } },
    { [[ep1\items\interactive\containers]], {
        "int_cardboard_box_02_l_opened"
    } },
    { [[ep1\items\interactive\doors]], {
        "int_doors_001__lifting_gate_a", "int_doors_002__maelstrom_factory_garage_rollup_door_a_ep1"
    } },
    { [[ep1\items\interactive\garbage]], {
        "int_garbage_001__corrugated_sheet_a_ep1"
    } },
    { [[ep1\items\interactive\lootable]], {
        "int_lootable_002__power_up_terminal"
    } },
    { [[ep1\items\interactive\public_utility]], {
        "int_public_utility_002__akebono_elevator_door"
    } },
    { [[ep1\items\interactive\recreation]], {
        "ball_r_soccer", "int_recreation_002__casino_table_roulette_b",
        "int_recreation_002__gym_equipment_ep1_a_bike_a"
    } },
    { [[ep1\items\light_crowd_items]], {
        "bottle_g_vodka", "q000__magazine_lite_ep1", "q306_drink_bottle_water_a"
    } },
    { [[ep1\prefabs\gameplay\exploration\debug_shapes]], {
        "cerberus_crate_vault", "cerberus_double_door", "cerberus_railing_vault", "cerberus_single_door",
        "vault_drop_roll_landing"
    } },
    { [[ep1\prefabs\gameplay\exploration\entities]], {
        "double_door_cerberus", "single_door_cerberus"
    } }
};
