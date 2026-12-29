(* SFX_File.v: the printed C text, printed/sfx64.inc, sha256
   e3e9e0520cba18f12357e524f91ddb829eb104863759135f825c7461e2d9d257,
   as one string. gen/text.py writes this file; the gate compares it with what that script prints. *)
From Coq Require Import String.
Open Scope string_scope.

Definition sfx64_file : string := "FN sfx_t sfx_shl64(uint hi, uint lo, uint n) {
  if (U32(n < 32u) != 0u) {
    if (U32(n == 0u) != 0u) {
      { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = hi; sfx_r.r1 = lo; return sfx_r; }
    } else {
      { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = ((hi << n) | (lo >> (32u - n))); sfx_r.r1 = (lo << n); return sfx_r; }
    }
  } else {
    if (U32(n < 64u) != 0u) {
      { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = (lo << (n - 32u)); sfx_r.r1 = 0u; return sfx_r; }
    } else {
      { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = 0u; sfx_r.r1 = 0u; return sfx_r; }
    }
  }
}

FN sfx_t sfx_shr64(uint hi, uint lo, uint n) {
  if (U32(n < 32u) != 0u) {
    if (U32(n == 0u) != 0u) {
      { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = hi; sfx_r.r1 = lo; return sfx_r; }
    } else {
      { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = (hi << n); sfx_r.r1 = ((lo >> n) | (hi << (32u - n))); return sfx_r; }
    }
  } else {
    if (U32(n < 64u) != 0u) {
      { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = 0u; sfx_r.r1 = (hi >> (n - 32u)); return sfx_r; }
    } else {
      { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = 0u; sfx_r.r1 = 0u; return sfx_r; }
    }
  }
}

FN sfx_t sfx_shr64_jam(uint hi, uint lo, uint n) {
  if (U32(n < 32u) != 0u) {
    if (U32(n == 0u) != 0u) {
      { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = hi; sfx_r.r1 = lo; return sfx_r; }
    } else {
      uint m = (32u - n);
      { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = (hi >> n); sfx_r.r1 = (((lo >> n) | (hi << m)) | U32((lo << m) != 0u)); return sfx_r; }
    }
  } else {
    if (U32(n < 64u) != 0u) {
      if (U32(n == 32u) != 0u) {
        { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = 0u; sfx_r.r1 = (hi | U32(lo != 0u)); return sfx_r; }
      } else {
        { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = 0u; sfx_r.r1 = ((hi >> (n - 32u)) | U32(((hi << (64u - n)) | lo) != 0u)); return sfx_r; }
      }
    } else {
      { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = 0u; sfx_r.r1 = U32((hi | lo) != 0u); return sfx_r; }
    }
  }
}

FN sfx_t sfx_add64(uint ah, uint al, uint bh, uint bl) {
  uint l = (al + bl);
  { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = ((ah + bh) + U32(l < al)); sfx_r.r1 = l; return sfx_r; }
}

FN sfx_t sfx_sub64(uint ah, uint al, uint bh, uint bl) {
  { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = ((ah - bh) - U32(al < bl)); sfx_r.r1 = (al - bl); return sfx_r; }
}

FN sfx_t sfx_clz32(uint x) {
  uint c = 0u;
  uint t = x;
  if (U32(t < 65536u) != 0u) {
    c = (c + 16u);
    t = (t << 16u);
  }
  if (U32(t < 16777216u) != 0u) {
    c = (c + 8u);
    t = (t << 8u);
  }
  if (U32(t < 268435456u) != 0u) {
    c = (c + 4u);
    t = (t << 4u);
  }
  if (U32(t < 1073741824u) != 0u) {
    c = (c + 2u);
    t = (t << 2u);
  }
  if (U32(t < 2147483648u) != 0u) {
    c = (c + 1u);
  }
  { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = c; return sfx_r; }
}

FN sfx_t sfx_norm64(uint hi, uint lo) {
  uint h = hi;
  uint l = lo;
  uint n = 0u;
  if (U32(h == 0u) != 0u) {
    h = l;
    l = 0u;
    n = 32u;
  }
  sfx_t t_c = sfx_clz32(h); uint c = t_c.r0;
  if (U32(c != 0u) != 0u) {
    h = ((h << c) | (l >> (32u - c)));
    l = (l << c);
  }
  { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = h; sfx_r.r1 = l; sfx_r.r2 = (n + c); return sfx_r; }
}

FN sfx_t sfx_pack_zero(uint sg, uint fb, uint eb) {
  sfx_t t_h_l = sfx_shl64(0u, sg, (fb + eb)); uint h = t_h_l.r0; uint l = t_h_l.r1;
  { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = h; sfx_r.r1 = l; return sfx_r; }
}

FN sfx_t sfx_pack_inf(uint sg, uint fb, uint eb) {
  sfx_t t_h_l = sfx_shl64(0u, ((sg << eb) | ((1u << eb) - 1u)), fb); uint h = t_h_l.r0; uint l = t_h_l.r1;
  { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = h; sfx_r.r1 = l; return sfx_r; }
}

FN sfx_t sfx_pack_qnan(uint fb, uint eb) {
  sfx_t t_h_l = sfx_shl64(0u, ((((1u << eb) - 1u) << 1u) | 1u), (fb - 1u)); uint h = t_h_l.r0; uint l = t_h_l.r1;
  { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = h; sfx_r.r1 = l; return sfx_r; }
}

FN sfx_t sfx_unpack(uint hi, uint lo, uint fb, uint eb) {
  uint emaxf = ((1u << eb) - 1u);
  sfx_t t_seh_sel = sfx_shr64(hi, lo, fb); uint seh = t_seh_sel.r0; uint sel = t_seh_sel.r1;
  sfx_t t_ssh_ssl = sfx_shr64(hi, lo, (fb + eb)); uint ssh = t_ssh_ssl.r0; uint ssl = t_ssh_ssl.r1;
  sfx_t t_mh_ml = sfx_shl64(hi, lo, (63u - fb)); uint mh = t_mh_ml.r0; uint ml = t_mh_ml.r1;
  uint e = (sel & emaxf);
  uint sg = (ssl & 1u);
  if (U32(e == emaxf) != 0u) {
    { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = sg; sfx_r.r1 = (2u + U32(((mh << 1u) | ml) != 0u)); sfx_r.r2 = 0u; sfx_r.r3 = mh; sfx_r.r4 = ml; return sfx_r; }
  } else {
    if (U32(e == 0u) != 0u) {
      if (U32((mh | ml) == 0u) != 0u) {
        { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = sg; sfx_r.r1 = 0u; sfx_r.r2 = 0u; sfx_r.r3 = mh; sfx_r.r4 = ml; return sfx_r; }
      } else {
        sfx_t t_nh_nl_n = sfx_norm64(mh, ml); uint nh = t_nh_nl_n.r0; uint nl = t_nh_nl_n.r1; uint n = t_nh_nl_n.r2;
        { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = sg; sfx_r.r1 = 1u; sfx_r.r2 = ((16386u - (1u << (eb - 1u))) - n); sfx_r.r3 = nh; sfx_r.r4 = nl; return sfx_r; }
      }
    } else {
      { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = sg; sfx_r.r1 = 1u; sfx_r.r2 = (e + (16385u - (1u << (eb - 1u)))); sfx_r.r3 = (mh | 2147483648u); sfx_r.r4 = ml; return sfx_r; }
    }
  }
}

FN sfx_t sfx_round_pack(uint sg, uint xe, uint hi, uint lo, uint fb, uint eb) {
  uint hb = (1u << (eb - 1u));
  uint eminx = (16386u - hb);
  uint emaxx = ((16384u + hb) - 1u);
  uint sh = (61u - fb);
  uint ebase = 0u;
  if (U32(emaxx < xe) != 0u) {
    sfx_t t_ih_il = sfx_pack_inf(sg, fb, eb); uint ih = t_ih_il.r0; uint il = t_ih_il.r1;
    { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = ih; sfx_r.r1 = il; return sfx_r; }
  }
  if (U32(eminx <= xe) != 0u) {
    ebase = (xe - eminx);
  } else {
    sh = (sh + (eminx - xe));
    if (U32(63u < sh) != 0u) {
      sh = 63u;
    }
  }
  sfx_t t_th_tl = sfx_shr64_jam(hi, lo, sh); uint th = t_th_tl.r0; uint tl = t_th_tl.r1;
  uint so = ((tl | (tl >> 2u)) & 1u);
  uint inc = ((tl >> 1u) & so);
  sfx_t t_kh_kl = sfx_shr64(th, tl, 2u); uint kh = t_kh_kl.r0; uint kl = t_kh_kl.r1;
  sfx_t t_oh_ol = sfx_shl64(0u, ((sg << eb) | ebase), fb); uint oh = t_oh_ol.r0; uint ol = t_oh_ol.r1;
  sfx_t t_rh_rl = sfx_add64(kh, kl, oh, (ol | inc)); uint rh = t_rh_rl.r0; uint rl = t_rh_rl.r1;
  { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = rh; sfx_r.r1 = rl; return sfx_r; }
}

FN sfx_t sfx_add(uint ah, uint al, uint bh, uint bl, uint fb, uint eb) {
  sfx_t t_asg_ak_ax_amh_aml = sfx_unpack(ah, al, fb, eb); uint asg = t_asg_ak_ax_amh_aml.r0; uint ak = t_asg_ak_ax_amh_aml.r1; uint ax = t_asg_ak_ax_amh_aml.r2; uint amh = t_asg_ak_ax_amh_aml.r3; uint aml = t_asg_ak_ax_amh_aml.r4;
  sfx_t t_bsg_bk_bx_bmh_bml = sfx_unpack(bh, bl, fb, eb); uint bsg = t_bsg_bk_bx_bmh_bml.r0; uint bk = t_bsg_bk_bx_bmh_bml.r1; uint bx = t_bsg_bk_bx_bmh_bml.r2; uint bmh = t_bsg_bk_bx_bmh_bml.r3; uint bml = t_bsg_bk_bx_bmh_bml.r4;
  if ((U32(ak == 3u) | U32(bk == 3u)) != 0u) {
    sfx_t t_qh_ql = sfx_pack_qnan(fb, eb); uint qh = t_qh_ql.r0; uint ql = t_qh_ql.r1;
    { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = qh; sfx_r.r1 = ql; return sfx_r; }
  }
  if (U32(ak == 2u) != 0u) {
    if ((U32(bk == 2u) & U32(asg != bsg)) != 0u) {
      sfx_t t_ph_pl = sfx_pack_qnan(fb, eb); uint ph = t_ph_pl.r0; uint pl = t_ph_pl.r1;
      { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = ph; sfx_r.r1 = pl; return sfx_r; }
    }
    { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = ah; sfx_r.r1 = al; return sfx_r; }
  }
  if (U32(bk == 2u) != 0u) {
    { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = bh; sfx_r.r1 = bl; return sfx_r; }
  }
  if (U32(ak == 0u) != 0u) {
    if (U32(bk == 0u) != 0u) {
      sfx_t t_oh_ol = sfx_pack_zero((asg & bsg), fb, eb); uint oh = t_oh_ol.r0; uint ol = t_oh_ol.r1;
      { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = oh; sfx_r.r1 = ol; return sfx_r; }
    }
    { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = bh; sfx_r.r1 = bl; return sfx_r; }
  }
  if (U32(bk == 0u) != 0u) {
    { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = ah; sfx_r.r1 = al; return sfx_r; }
  }
  uint gs = asg;
  uint gx = ax;
  uint gh = amh;
  uint gl = aml;
  uint ss = bsg;
  uint sx = bx;
  uint sh = bmh;
  uint sl = bml;
  if ((U32(ax < bx) | (U32(ax == bx) & (U32(amh < bmh) | (U32(amh == bmh) & U32(aml < bml))))) != 0u) {
    gs = bsg;
    gx = bx;
    gh = bmh;
    gl = bml;
    ss = asg;
    sx = ax;
    sh = amh;
    sl = aml;
  }
  uint d = (gx - sx);
  uint xe = gx;
  uint zh = 0u;
  uint zl = 0u;
  if (U32(gs == ss) != 0u) {
    sfx_t t_uh_ul = sfx_shr64_jam(sh, sl, (d + 1u)); uint uh = t_uh_ul.r0; uint ul = t_uh_ul.r1;
    sfx_t t_vh_vl = sfx_add64((gh >> 1u), ((gl >> 1u) | (gh << 31u)), uh, ul); uint vh = t_vh_vl.r0; uint vl = t_vh_vl.r1;
    if (U32(2147483648u <= vh) != 0u) {
      xe = (xe + 1u);
      zh = vh;
      zl = vl;
    } else {
      xe = xe;
      zh = ((vh << 1u) | (vl >> 31u));
      zl = (vl << 1u);
    }
  } else {
    sfx_t t_wh_wl = sfx_shr64_jam(sh, sl, d); uint wh = t_wh_wl.r0; uint wl = t_wh_wl.r1;
    sfx_t t_yh_yl = sfx_sub64(gh, gl, wh, wl); uint yh = t_yh_yl.r0; uint yl = t_yh_yl.r1;
    if (U32(yh < 2147483648u) != 0u) {
      if (U32((yh | yl) == 0u) != 0u) {
        sfx_t t_eh_el = sfx_pack_zero(0u, fb, eb); uint eh = t_eh_el.r0; uint el = t_eh_el.r1;
        { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = eh; sfx_r.r1 = el; return sfx_r; }
      }
      if (U32(1073741824u <= yh) != 0u) {
        xe = (xe - 1u);
        zh = ((yh << 1u) | (yl >> 31u));
        zl = (yl << 1u);
      } else {
        sfx_t t_nh_nl_n = sfx_norm64(yh, yl); uint nh = t_nh_nl_n.r0; uint nl = t_nh_nl_n.r1; uint n = t_nh_nl_n.r2;
        xe = (xe - n);
        zh = nh;
        zl = nl;
      }
    } else {
      xe = xe;
      zh = yh;
      zl = yl;
    }
  }
  sfx_t t_rh_rl = sfx_round_pack(gs, xe, zh, zl, fb, eb); uint rh = t_rh_rl.r0; uint rl = t_rh_rl.r1;
  { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = rh; sfx_r.r1 = rl; return sfx_r; }
}

FN sfx_t sfx_flip(uint hi, uint lo, uint fb, uint eb) {
  uint s = (fb + eb);
  if (U32(32u <= s) != 0u) {
    { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = (hi ^ (1u << (s - 32u))); sfx_r.r1 = lo; return sfx_r; }
  } else {
    { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = hi; sfx_r.r1 = (lo ^ (1u << s)); return sfx_r; }
  }
}

FN sfx_t sfx_mag(uint hi, uint lo, uint fb, uint eb) {
  uint s = (fb + eb);
  if (U32(32u <= s) != 0u) {
    { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = (hi & ((1u << (s - 32u)) - 1u)); sfx_r.r1 = lo; return sfx_r; }
  } else {
    { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = hi; sfx_r.r1 = (lo & ((1u << s) - 1u)); return sfx_r; }
  }
}

FN sfx_t sfx_sign(uint hi, uint lo, uint fb, uint eb) {
  uint s = (fb + eb);
  if (U32(32u <= s) != 0u) {
    { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = ((hi >> (s - 32u)) & 1u); return sfx_r; }
  } else {
    { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = ((lo >> s) & 1u); return sfx_r; }
  }
}

FN sfx_t sfx_sub(uint ah, uint al, uint bh, uint bl, uint fb, uint eb) {
  sfx_t t_nh_nl = sfx_flip(bh, bl, fb, eb); uint nh = t_nh_nl.r0; uint nl = t_nh_nl.r1;
  sfx_t t_rh_rl = sfx_add(ah, al, nh, nl, fb, eb); uint rh = t_rh_rl.r0; uint rl = t_rh_rl.r1;
  { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = rh; sfx_r.r1 = rl; return sfx_r; }
}

FN sfx_t sfx_cmp3(uint ah, uint al, uint bh, uint bl, uint fb, uint eb) {
  sfx_t t_mh_ml = sfx_mag(ah, al, fb, eb); uint mh = t_mh_ml.r0; uint ml = t_mh_ml.r1;
  sfx_t t_nh_nl = sfx_mag(bh, bl, fb, eb); uint nh = t_nh_nl.r0; uint nl = t_nh_nl.r1;
  sfx_t t_ph_pl = sfx_pack_inf(0u, fb, eb); uint ph = t_ph_pl.r0; uint pl = t_ph_pl.r1;
  if (((U32(ph < mh) | (U32(mh == ph) & U32(pl < ml))) | (U32(ph < nh) | (U32(nh == ph) & U32(pl < nl)))) != 0u) {
    { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = 3u; return sfx_r; }
  }
  if ((((mh | ml) | nh) | nl) != 0u) {
    sfx_t t_sa = sfx_sign(ah, al, fb, eb); uint sa = t_sa.r0;
    sfx_t t_sb = sfx_sign(bh, bl, fb, eb); uint sb = t_sb.r0;
    if (U32(sa != sb) != 0u) {
      if (sa != 0u) {
        { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = 0u; return sfx_r; }
      } else {
        { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = 2u; return sfx_r; }
      }
    }
    if ((U32(mh < nh) | (U32(mh == nh) & U32(ml < nl))) != 0u) {
      if (sa != 0u) {
        { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = 2u; return sfx_r; }
      } else {
        { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = 0u; return sfx_r; }
      }
    }
    if ((U32(mh != nh) | U32(ml != nl)) != 0u) {
      if (sa != 0u) {
        { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = 0u; return sfx_r; }
      } else {
        { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = 2u; return sfx_r; }
      }
    }
  }
  { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = 1u; return sfx_r; }
}

FN sfx_t sfx_conv(uint hi, uint lo, uint fb, uint eb, uint gb, uint hb) {
  sfx_t t_sg_kind_xe_mh_ml = sfx_unpack(hi, lo, fb, eb); uint sg = t_sg_kind_xe_mh_ml.r0; uint kind = t_sg_kind_xe_mh_ml.r1; uint xe = t_sg_kind_xe_mh_ml.r2; uint mh = t_sg_kind_xe_mh_ml.r3; uint ml = t_sg_kind_xe_mh_ml.r4;
  if (U32(kind == 3u) != 0u) {
    sfx_t t_qh_ql = sfx_pack_qnan(gb, hb); uint qh = t_qh_ql.r0; uint ql = t_qh_ql.r1;
    { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = qh; sfx_r.r1 = ql; return sfx_r; }
  }
  if (U32(kind == 2u) != 0u) {
    sfx_t t_ih_il = sfx_pack_inf(sg, gb, hb); uint ih = t_ih_il.r0; uint il = t_ih_il.r1;
    { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = ih; sfx_r.r1 = il; return sfx_r; }
  }
  if (U32(kind == 0u) != 0u) {
    sfx_t t_oh_ol = sfx_pack_zero(sg, gb, hb); uint oh = t_oh_ol.r0; uint ol = t_oh_ol.r1;
    { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = oh; sfx_r.r1 = ol; return sfx_r; }
  }
  sfx_t t_rh_rl = sfx_round_pack(sg, xe, mh, ml, gb, hb); uint rh = t_rh_rl.r0; uint rl = t_rh_rl.r1;
  { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = rh; sfx_r.r1 = rl; return sfx_r; }
}

FN sfx_t sfx_mul32(uint a, uint b) {
  uint a0 = (a & 65535u);
  uint a1 = (a >> 16u);
  uint b0 = (b & 65535u);
  uint b1 = (b >> 16u);
  uint p = (a0 * b0);
  uint q = (a0 * b1);
  uint r = (a1 * b0);
  uint s = (a1 * b1);
  uint m = (q + (p >> 16u));
  uint n = (r + (m & 65535u));
  { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = ((s + (m >> 16u)) + (n >> 16u)); sfx_r.r1 = ((n << 16u) | (p & 65535u)); return sfx_r; }
}

FN sfx_t sfx_mul64(uint ah, uint al, uint bh, uint bl) {
  sfx_t t_ah0_al0 = sfx_mul32(al, bl); uint ah0 = t_ah0_al0.r0; uint al0 = t_ah0_al0.r1;
  sfx_t t_ah1_al1 = sfx_mul32(al, bh); uint ah1 = t_ah1_al1.r0; uint al1 = t_ah1_al1.r1;
  sfx_t t_ah2_al2 = sfx_mul32(ah, bl); uint ah2 = t_ah2_al2.r0; uint al2 = t_ah2_al2.r1;
  sfx_t t_ah3_al3 = sfx_mul32(ah, bh); uint ah3 = t_ah3_al3.r0; uint al3 = t_ah3_al3.r1;
  uint t1 = (ah0 + al1);
  uint c1 = U32(t1 < al1);
  uint u1 = (t1 + al2);
  uint c2 = U32(u1 < al2);
  uint t2 = (ah1 + ah2);
  uint c3 = U32(t2 < ah2);
  uint u2 = (t2 + al3);
  uint c4 = U32(u2 < al3);
  uint cc = (c1 + c2);
  uint v2 = (u2 + cc);
  uint c5 = U32(v2 < cc);
  { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = (((ah3 + c3) + c4) + c5); sfx_r.r1 = v2; sfx_r.r2 = u1; sfx_r.r3 = al0; return sfx_r; }
}

FN sfx_t sfx_mul(uint ah, uint al, uint bh, uint bl) {
  sfx_t t_asg_ak_ax_amh_aml = sfx_unpack(ah, al, 52u, 11u); uint asg = t_asg_ak_ax_amh_aml.r0; uint ak = t_asg_ak_ax_amh_aml.r1; uint ax = t_asg_ak_ax_amh_aml.r2; uint amh = t_asg_ak_ax_amh_aml.r3; uint aml = t_asg_ak_ax_amh_aml.r4;
  sfx_t t_bsg_bk_bx_bmh_bml = sfx_unpack(bh, bl, 52u, 11u); uint bsg = t_bsg_bk_bx_bmh_bml.r0; uint bk = t_bsg_bk_bx_bmh_bml.r1; uint bx = t_bsg_bk_bx_bmh_bml.r2; uint bmh = t_bsg_bk_bx_bmh_bml.r3; uint bml = t_bsg_bk_bx_bmh_bml.r4;
  uint sg = (asg ^ bsg);
  if ((U32(ak != 1u) | U32(bk != 1u)) != 0u) {
    if ((U32(ak == 3u) | U32(bk == 3u)) != 0u) {
      sfx_t t_qh_ql = sfx_pack_qnan(52u, 11u); uint qh = t_qh_ql.r0; uint ql = t_qh_ql.r1;
      { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = qh; sfx_r.r1 = ql; return sfx_r; }
    }
    if ((U32(ak == 2u) | U32(bk == 2u)) != 0u) {
      if ((U32(ak == 0u) | U32(bk == 0u)) != 0u) {
        sfx_t t_ph_pl = sfx_pack_qnan(52u, 11u); uint ph = t_ph_pl.r0; uint pl = t_ph_pl.r1;
        { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = ph; sfx_r.r1 = pl; return sfx_r; }
      }
      sfx_t t_ih_il = sfx_pack_inf(sg, 52u, 11u); uint ih = t_ih_il.r0; uint il = t_ih_il.r1;
      { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = ih; sfx_r.r1 = il; return sfx_r; }
    }
    sfx_t t_oh_ol = sfx_pack_zero(sg, 52u, 11u); uint oh = t_oh_ol.r0; uint ol = t_oh_ol.r1;
    { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = oh; sfx_r.r1 = ol; return sfx_r; }
  }
  sfx_t t_w3_w2_w1_w0 = sfx_mul64(amh, aml, bmh, bml); uint w3 = t_w3_w2_w1_w0.r0; uint w2 = t_w3_w2_w1_w0.r1; uint w1 = t_w3_w2_w1_w0.r2; uint w0 = t_w3_w2_w1_w0.r3;
  uint xe = ((ax + bx) - 16384u);
  uint zh = w3;
  uint zl = w2;
  if (U32(2147483648u <= zh) != 0u) {
    xe = (xe + 1u);
  } else {
    zh = ((zh << 1u) | (zl >> 31u));
    zl = (zl << 1u);
  }
  sfx_t t_rh_rl = sfx_round_pack(sg, xe, zh, (zl | U32((w1 | w0) != 0u)), 52u, 11u); uint rh = t_rh_rl.r0; uint rl = t_rh_rl.r1;
  { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = rh; sfx_r.r1 = rl; return sfx_r; }
}

FN sfx_t sfx_div(uint ah, uint al, uint bh, uint bl) {
  sfx_t t_asg_ak_ax_amh_aml = sfx_unpack(ah, al, 52u, 11u); uint asg = t_asg_ak_ax_amh_aml.r0; uint ak = t_asg_ak_ax_amh_aml.r1; uint ax = t_asg_ak_ax_amh_aml.r2; uint amh = t_asg_ak_ax_amh_aml.r3; uint aml = t_asg_ak_ax_amh_aml.r4;
  sfx_t t_bsg_bk_bx_bmh_bml = sfx_unpack(bh, bl, 52u, 11u); uint bsg = t_bsg_bk_bx_bmh_bml.r0; uint bk = t_bsg_bk_bx_bmh_bml.r1; uint bx = t_bsg_bk_bx_bmh_bml.r2; uint bmh = t_bsg_bk_bx_bmh_bml.r3; uint bml = t_bsg_bk_bx_bmh_bml.r4;
  uint sg = (asg ^ bsg);
  if ((U32(ak != 1u) | U32(bk != 1u)) != 0u) {
    if ((U32(ak == 3u) | U32(bk == 3u)) != 0u) {
      sfx_t t_qnh_qnl = sfx_pack_qnan(52u, 11u); uint qnh = t_qnh_qnl.r0; uint qnl = t_qnh_qnl.r1;
      { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = qnh; sfx_r.r1 = qnl; return sfx_r; }
    }
    if (U32(ak == 2u) != 0u) {
      if (U32(bk == 2u) != 0u) {
        sfx_t t_pnh_pnl = sfx_pack_qnan(52u, 11u); uint pnh = t_pnh_pnl.r0; uint pnl = t_pnh_pnl.r1;
        { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = pnh; sfx_r.r1 = pnl; return sfx_r; }
      }
      sfx_t t_ih_il = sfx_pack_inf(sg, 52u, 11u); uint ih = t_ih_il.r0; uint il = t_ih_il.r1;
      { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = ih; sfx_r.r1 = il; return sfx_r; }
    }
    if (U32(bk == 2u) != 0u) {
      sfx_t t_oh_ol = sfx_pack_zero(sg, 52u, 11u); uint oh = t_oh_ol.r0; uint ol = t_oh_ol.r1;
      { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = oh; sfx_r.r1 = ol; return sfx_r; }
    }
    if (U32(bk == 0u) != 0u) {
      if (U32(ak == 0u) != 0u) {
        sfx_t t_onh_onl = sfx_pack_qnan(52u, 11u); uint onh = t_onh_onl.r0; uint onl = t_onh_onl.r1;
        { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = onh; sfx_r.r1 = onl; return sfx_r; }
      }
      sfx_t t_jh_jl = sfx_pack_inf(sg, 52u, 11u); uint jh = t_jh_jl.r0; uint jl = t_jh_jl.r1;
      { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = jh; sfx_r.r1 = jl; return sfx_r; }
    }
    sfx_t t_zh_zl = sfx_pack_zero(sg, 52u, 11u); uint zh = t_zh_zl.r0; uint zl = t_zh_zl.r1;
    { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = zh; sfx_r.r1 = zl; return sfx_r; }
  }
  uint rh = (amh >> 2u);
  uint rl = ((aml >> 2u) | (amh << 30u));
  uint dh = (bmh >> 2u);
  uint dl = ((bml >> 2u) | (bmh << 30u));
  uint qh = 0u;
  uint ql = 0u;
  uint i = 0u;
  for (uint sfx_i = 0u; sfx_i < 55u; sfx_i++) {
    sfx_t t_th_tl = sfx_sub64(rh, rl, dh, dl); uint th = t_th_tl.r0; uint tl = t_th_tl.r1;
    if (U32(th < 2147483648u) != 0u) {
      rh = th;
      rl = tl;
      if (U32(i < 32u) != 0u) {
        qh = (qh | (2147483648u >> i));
      } else {
        ql = (ql | (2147483648u >> (i - 32u)));
      }
    }
    rh = ((rh << 1u) | (rl >> 31u));
    rl = (rl << 1u);
    i = (i + 1u);
  }
  uint xe = ((ax + 16384u) - bx);
  if (U32(qh < 2147483648u) != 0u) {
    qh = ((qh << 1u) | (ql >> 31u));
    ql = (ql << 1u);
    xe = (xe - 1u);
  }
  sfx_t t_sh_sl = sfx_round_pack(sg, xe, qh, (ql | U32((rh | rl) != 0u)), 52u, 11u); uint sh = t_sh_sl.r0; uint sl = t_sh_sl.r1;
  { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = sh; sfx_r.r1 = sl; return sfx_r; }
}

FN sfx_t sfx_sqrt(uint ah, uint al) {
  sfx_t t_sg_kind_xe_mh_ml = sfx_unpack(ah, al, 52u, 11u); uint sg = t_sg_kind_xe_mh_ml.r0; uint kind = t_sg_kind_xe_mh_ml.r1; uint xe = t_sg_kind_xe_mh_ml.r2; uint mh = t_sg_kind_xe_mh_ml.r3; uint ml = t_sg_kind_xe_mh_ml.r4;
  if (U32(kind == 3u) != 0u) {
    sfx_t t_qnh_qnl = sfx_pack_qnan(52u, 11u); uint qnh = t_qnh_qnl.r0; uint qnl = t_qnh_qnl.r1;
    { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = qnh; sfx_r.r1 = qnl; return sfx_r; }
  }
  if (U32(kind == 0u) != 0u) {
    { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = ah; sfx_r.r1 = al; return sfx_r; }
  }
  if (U32(sg != 0u) != 0u) {
    sfx_t t_pnh_pnl = sfx_pack_qnan(52u, 11u); uint pnh = t_pnh_pnl.r0; uint pnl = t_pnh_pnl.r1;
    { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = pnh; sfx_r.r1 = pnl; return sfx_r; }
  }
  if (U32(kind == 2u) != 0u) {
    { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = ah; sfx_r.r1 = al; return sfx_r; }
  }
  sfx_t t_wh_wl = sfx_shr64(mh, ml, 10u); uint wh = t_wh_wl.r0; uint wl = t_wh_wl.r1;
  if (U32((xe & 1u) != 0u) != 0u) {
    wh = ((wh << 1u) | (wl >> 31u));
    wl = (wl << 1u);
  }
  uint qh = 0u;
  uint ql = 0u;
  uint pos = 53u;
  for (uint sfx_i = 0u; sfx_i < 54u; sfx_i++) {
    uint th = qh;
    uint tl = ql;
    if (U32(32u <= pos) != 0u) {
      th = (th | (1u << (pos - 32u)));
    } else {
      tl = (tl | (1u << pos));
    }
    sfx_t t_dh_dl = sfx_sub64(wh, wl, th, tl); uint dh = t_dh_dl.r0; uint dl = t_dh_dl.r1;
    if (U32(dh < 2147483648u) != 0u) {
      wh = dh;
      wl = dl;
      if (U32(32u <= (pos + 1u)) != 0u) {
        qh = (qh | (1u << ((pos + 1u) - 32u)));
      } else {
        ql = (ql | (1u << (pos + 1u)));
      }
    }
    wh = ((wh << 1u) | (wl >> 31u));
    wl = (wl << 1u);
    pos = (pos - 1u);
  }
  sfx_t t_yh_yl = sfx_shl64(qh, ql, 9u); uint yh = t_yh_yl.r0; uint yl = t_yh_yl.r1;
  sfx_t t_rh_rl = sfx_round_pack(0u, ((xe >> 1u) + 8192u), yh, (yl | U32((wh | wl) != 0u)), 52u, 11u); uint rh = t_rh_rl.r0; uint rl = t_rh_rl.r1;
  { sfx_t sfx_r = SFX_ZERO; sfx_r.r0 = rh; sfx_r.r1 = rl; return sfx_r; }
}
".
