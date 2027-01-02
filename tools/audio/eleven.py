# Thai voices from ElevenLabs (eleven_v4): one order per voice, many sentences in it; cut apart by the times of the words.
#   python3 eleven.py --orders [--all]       what to send: voice, letters (= credits), text. --all: attack and death of the minions too
#   python3 eleven.py <order> <file.mp3> <status.json> <out dir>    cut one delivered file into <file>_th.wav, ready for lines.py
# Free plan: the recordings may be used without earning money and "elevenlabs.io" must be named (credits page).
import json, re, subprocess, sys, os
import numpy as np
D = os.path.dirname(os.path.abspath(__file__)) + '/'
VOICE = {'aoi': 'xjNxaM8K3j5cMpd9di17', 'nop': 'CH1ddGBNkk8ilxfxi8q9', 'dara': 'sicANd5TI81O5vEUpbE9', 'mek': 'SM3E1sNg6mdrBZPBWDDr', 'arm': 'H2FYkCaatPb6OYfR99Qk', 'mogul': 'k4CUDwtFMTKqVsr4eWgx', 'ruk': 'LDwB7W9rPd905yphLFW3', 'korn': 'SKRUiO9HMAwwK41bEXWs', 'niti': 'Qj97RpQdBKTDtsGeX3Sl', 'due': 'Ufy7DgxcKpYdscsVgm0F', 'noon': '32zqQlhck0djKKcStLSB', 'oun': 'J74sJJ88Bjn1yGooQdX9', 'bam': 'scgU6ZJiWEWXd0MseTzb', 'chom': '94SpWO3E5QCOpUNn5J05'}
WHO = {
 'aoi': '[softly] tale_intro1 tale_intro2 tale_intro3 boss_red_moon_wolf',
 'nop1': '[elderly voice] [warmly] tale_1 tale_2', 'nop2': '[elderly voice] [warmly] tale_3 tale_4 tale_5 tale_last',
 'nop3': '[elderly voice] ac_chapel_caretaker chf_ice_box_attendant nj_tengu gls_hushing_chime sw_frostbound_guard neu_vengeful_prisoner',
 'dara': '[deep voice] boss_nameless_ronin lord_nameless_ronin boss_blade_of_nightfall nj_cursed_ronin th_corvin_master_assassin nj_shinobi sw_crimson_knight clk_minute_hand_duelist',
 'mek': '[deep voice] boss_rakta_ember_tiger boss_general_stoneback boss_pharaoh_of_ash lord_pharaoh_of_ash chf_elder_sourdough gls_stained_glass_giant gs_ruin_sentinel clk_vault_doorman sw_orc_warrior',
 'arm': '[loud, rough] boss_warchief_ugarth lord_warchief_ugarth boss_captain_drownbeard lord_captain_drownbeard neu_orc_veteran clk_belltower_bruiser clk_pendulum_wrecker tk_sunfist_champion mg_tempest_rider',
 'mogul': '[raspy] boss_beelzebub boss_baphomet gs_ace_of_the_outlaws gs_dust_road_outlaw gls_diamond_cutter mc_bram_master_smith chf_pastry_moulder clk_caravan_timekeeper',
 'ruk': 'boss_osiris boss_fallen_bishop boss_thorn_lich sw_sir_aldous_lord_knight clk_captain_of_the_hours clk_veteran_of_yesterday nv_moth_guardian gls_keeper_of_glass_hounds',
 'korn': '[whispers] boss_gilded_scarab boss_lord_of_the_last_candle boss_serpent_oracle boss_doppelganger boss_ifrit nj_shadowmaster clk_noon_blade_of_day',
 'niti': '[excited] gls_mirror_juggler clk_pocketwatch_thief clk_sundial_vendor gls_bellows_boy gls_pane_bearer neu_kobold_archer tk_club_goblin tk_paper_charm_boy tok_dough_man chf_spice_smuggler gs_puppet_heir',
 'due': 'boss_queen_of_wasps boss_antlion_empress gls_molten_thread mg_clocktower_witch mg_ysolde_high_wizard gls_needle_etcher clk_archivist_of_what_ifs gls_master_of_measures',
 'oun': '[gently] boss_lady_of_foxfires ac_clemence_high_priestess ac_seraph_of_dawn ac_sister_clemence neu_lodestar_storage gls_workshop_medic',
 'bam': 'neu_duchess_of_thorns neu_medusa neu_porcelain_violinist clk_queen_of_the_stopped_lake gls_copyist_and_reflection',
 'chom': 'boss_pale_widow boss_valkyrie_of_dawn lord_valkyrie_of_dawn ar_linnea_eagle_eye ar_wolf_rider clk_spyglass_sentry tok_dawn_maiden',
 'noon': '[cute] nv_prodigy ac_little_shield_angel tk_paper_charm_girl nj_kimono_doll tok_holy_spirit'}
def rows(f): l = [x.split('\t') for x in open(D + f, encoding='utf8').read().split('\n') if x]; return [dict(zip(l[0], x)) for x in l[1:]]
TALE = [(r['file'], r['line_th']) for r in rows('vo_tale.tsv')]; MIN = {r['card_id']: r for r in rows('vo_script_th.tsv')}
MAX = 300; WHOLE = ('nop1', 'nop2', 'dara', 'mek', 'aoi') # these went out in one piece
def order(o, full=False):
    if '.' in o:
        o, n = o.split('.'); tags, l = order(o, full); parts = [[]]; c = 0
        for x in l:
            if c + len(x[1]) > MAX and x[0].rsplit('_', 1)[1] in ('play', 'meet'): parts.append([]); c = 0
            parts[-1].append(x); c += len(x[1])
        return tags, parts[int(n) - 1] if int(n) <= len(parts) else []
    tags = re.findall(r'\[[^\]]+\]', WHO[o]); out = []
    for w in re.sub(r'\[[^\]]+\]', '', WHO[o]).split():
        if w in MIN: out += [(w + '_' + k, MIN[w][k + '_th']) for k in (('play', 'attack', 'death') if full else ('play',))]
        else: l = [t for t in TALE if t[0] == w or t[0].startswith(w + '_')]; assert l, w; out += l
    return ' '.join(tags), out
def prompt(o, full=False): tags, l = order(o, full); return (tags + ' ' if tags else '') + '\n\n'.join(('[softly] ' if k.startswith('boss') and k.endswith('_lit') and 'soft' not in tags and 'whisper' not in tags else '') + t for k, t in l)
bare = lambda s: re.sub(r'[\s….,!?\-"]+|\[[^\]]*\]', '', s)
def by_words(W, l): # from..to of every sentence, by the times of the words
    spans = []; L = [len(bare(t)) for _, t in l]; tag = False; i = 0; start = None; got = ''
    for w in W:
        x = w['text']
        if '[' in x: tag = True
        if tag or not bare(x):
            if ']' in x: tag = False
            continue
        if start is None: start = w['start']
        got += bare(x)
        if len(got) >= L[i]: assert got == bare(l[i][1]), (i, got, bare(l[i][1])); spans.append((start, w['end'])); i += 1; got = ''; start = None
        if i == len(l): break
    assert i == len(l), ('sentences found', i, 'of', len(l)); return [((a[1] - .15), b[0] + .1) for a, b in zip(spans, spans[1:])]
def by_pauses(e, R, l): # no times given: those pauses that are long and lie where the letters say
    h = 441; v = e[::h]; q = v < v.max() * .035; P = []; i = 0
    while i < len(q):
        if q[i]:
            j = i
            while j < len(q) and q[j]: j += 1
            if j - i >= 12 and i > 0 and j < len(q): P.append((i * h / R, j * h / R))
            i = j
        else: i += 1
    on = np.where(~q)[0]; t0, t1 = on[0] * h / R, on[-1] * h / R; L = [len(bare(t)) + 3 + 4 * t.rstrip('. ').count('...') + 2 * t.rstrip().count(' ') + (2 if t.endswith('...') else 0) for _, t in l]; N = len(l) - 1; best = {(-1, 0): (0., [])}
    inner = sum(b - a for a, b in sorted(P, key=lambda p: p[0] - p[1])[:N]); rate = (t1 - t0 - inner) / sum(L); assert len(P) >= N, ('pauses', len(P), 'of', N)
    for k in range(N):
        new = {}
        for (i, _), (c, w) in best.items():
            s = t0 if i < 0 else P[i][1]
            for j in range(i + 1, len(P)):
                d = (P[j][0] - s) / (L[k] * rate); cost = c + (4 * np.log(max(d, .05))) ** 2 * (.35 + L[k] / 30) - 4 * min(P[j][1] - P[j][0], 1.2)
                if (j, 0) not in new or new[(j, 0)][0] > cost: new[(j, 0)] = (cost, w + [j])
        best = new
    w = min(((c + (4 * np.log(max((t1 - P[i][1]) / (L[-1] * rate), .05))) ** 2 * .5, w) for (i, _), (c, w) in best.items()), key=lambda q: q[0])[1]; return [P[j] for j in w]
def cut(o, src, status, out, full=False):
    l = order(o, full)[1]; R = 44100; d = json.load(open(status)) if os.path.exists(status) else {'media': [{}]}
    x = np.frombuffer(subprocess.run(['ffmpeg', '-v', 'quiet', '-i', src, '-ac', '1', '-ar', str(R), '-f', 'f32le', '-'], capture_output=True).stdout, np.float32); e = np.sqrt(np.convolve(x ** 2, np.ones(2205) / 2205, 'same')); os.makedirs(out, exist_ok=True); cutat = [0]
    W = d['media'][0].get('words'); G = by_words(W, l) if W else by_pauses(e, R, l); print('by', 'words' if W else 'pauses', [round(b - a, 2) for a, b in G])
    for a, b in G: p, q = int(a * R), int(b * R); q = max(q, p + 2205); cutat.append(p + int(np.argmin(e[p:q]))) # the quietest moment between two sentences
    cutat.append(len(x))
    for (k, t), a, b in zip(l, cutat, cutat[1:]): subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(R), '-ac', '1', '-i', '-', '%s/%s_th.wav' % (out, k)], input=x[a:b].tobytes(), check=True); v = e[a:b]; on = np.where(v > e.max() * .03)[0]; s = (on[-1] - on[0]) / R; print('%-40s %.1f s  %.1f letters/s' % (k, s, len(bare(t)) / s))
if __name__ == '__main__':
    full = '--all' in sys.argv; a = [x for x in sys.argv[1:] if x != '--all']
    if a[0] == '--orders':
        said = [w for o in WHO for w, _ in order(o)[1]]; miss = [t[0] for t in TALE if t[0] not in said] + [k for k in MIN if k + '_play' not in said]; twice = {w for w in said if said.count(w) > 1}; print('without a voice:', miss, 'twice:', twice); s = 0
        for o in [q for w in WHO for q in ([w] if w in WHOLE else [w + '.%d' % i for i in range(1, 9) if order(w + '.%d' % i, full)[1]])]: p = prompt(o, full); s += len(p); print('\n==', o, VOICE[re.sub(r'[\d.]', '', o)], len(p)); print(p) if len(a) > 1 and a[1] in (o, 'text') else None
        print('\nall', s)
    else: cut(*a[:4], full)
