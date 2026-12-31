"""What each colour of the parts is made of (WP-227): the number of its square in grain.png, by the colour's name. Vertices carry it in the fourth
value of their colour, with the way the grain runs: (kind * 4 + axis) / 255 (axis 0 x, 1 y, 2 z). part.gdshader reads it."""
WOOD, BAMBOO, BRUSHED, SHEET, PLASTIC, CLOTH, CHINA, CARD, STONE, RUBBER, BAKED, WICKER, LEATHER, BARK, FILM = range(1, 16)
NAMES = {
    WOOD: "wood wood_dark wood_pale walnut rosewood rosewood_d oak ply ply_y slat kara_wood drift barrel board plank laminate case_wine tray",
    BAMBOO: "bamboo tatami reed", WICKER: "bambooware wicker rattan straw",
    BRUSHED: "steel steel_i stainless sst alu champ chrome chrome_i zinc steel_pan nozzle shine wire blade brass copper steel_dark foil_plate fish_skin cagewire iron_pot gilt goldleaf gold cake_gold gilt_paper reflect",
    SHEET: "bottle_o2 tint_metal tint_dark red_metal blue_metal yellow_metal gasgrey gasblue iron_i iron gunmetal enamel acwhite clinwhite container_r container_b container_g container_o cater_blue van_blue shipwhite shipgrey shipred shipblue hullwhite hullblue hullred hullblack hullgreen straddle box_grey track frame frame_dark hatch deckgrey deckpaint jetwhite jetblue jetgrey jetpink carwhite carblue tankwhite bump metroblue steelwhite avgas rust ruststain stripe_y stripe_k line hazard bronze lampred deskgrey shopgrey shopwhite boardmetal oil_red oil_red_d fortred plate_m teal_p red_p straddle",
    CLOTH: "tint_cloth cloth_white cloth_grey cloth_navy cloth_olive cloth_red cloth_wed navy_cloth knit_k knit_c knit_r knit_g knit_w velvet denim quilt_w linen felt felt_band curtain curtain2 curtain_blue canvas_g canvas_d sailcloth net_g net_b mint ticking baize plush_y plush_g fur fur_white fur_orange apron_blue jacket jacket_w glove_grey glove_blue cap_navy lace tentb tentd sash_red jar_cloth strap foamk holddark belt_warm agei_sauce_cloth",
    CHINA: "porc_w porc_y porc_p glass glass_green glass_brown clear bottle marble marble_d marble_r marble_s jade jadeg tile_g tile_o tile_b glass_st lampglass lampwhite amberglass pane pane2 frost mirror mirror_i acryl water tea oil_black soup broth caramel scr screen_g screen_b screenlit screen_on tv vanity melamine dragon meg_white jug clay_cup tea_iced broth_t agei_sauce helmet bulb_w led_g led_a led_r ledg ledr canopy inside ivory dice_w eye_cat eye_cat_o congee custard clear_pvc clay_tea celadon oil_y soy dish_g",
    CARD: "paper paper_old paper_white card kraft tag tag_y tag_r tissue_box cashpink cashblue wishred wishpaper copy_paper print_grey envelope_r case meal_box lampion lampion_on box_card crate_card",
    STONE: "conc conc_dark stone_w stone_g granite_l washstone washstone_d brick oldbrick pot pot_dark soil tiles_grey palace_r palace_w palace_g jar_brown rot ginger foam skin_god float_o",
    RUBBER: "tyre rubber boot gumboot gumsole cable black",
    BAKED: "bun bunw fried tofu_gold tofu_dark tofu_in cake cake_puff agei_skin rice rice_w meat squid fish_fried jiao jiao_flat fishball noodle sausage greens cabbage chilli tea_egg",
    LEATHER: "leather leather_black leather_book vinyl_k vinyl_b tan_l seatblue seatprio seat",
    BARK: "bark rope rope_white", FILM: "foil bag_r bag_red bag_c bag_stripe tape_red tape_b tape_yellow tape_blue tape_black tarp liner liner_d canopy_film",
}
KIND = {n: k for k, s in NAMES.items() for n in s.split()}
# from how near a thing is looked at: a round one's sides must not show from there (the corner's height under two dots of 1920)
FROM = .7; DOT = 1.309 / 1920


def sides(q, size, least, most=40):
    """How many sides a round of radius q takes on a piece `size` across."""
    import math
    sag = 3.0 * DOT * max(FROM, 1.2 * size); return least if q <= sag else int(min(max(least, math.ceil(math.pi / math.acos(1 - sag / q))), most))


def kind_of(name, rough, metal):
    """The kind of a colour by its name; one that is given in numbers, by how it shines."""
    if name in KIND: return KIND[name]
    r = rough - 2 if rough >= 2 else rough
    if metal > .5: return BRUSHED
    if metal > .04: return SHEET
    return CLOTH if r > .93 else STONE if r > .84 else CARD if r > .72 else PLASTIC if r > .2 else CHINA
