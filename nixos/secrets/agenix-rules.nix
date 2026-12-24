let
  lab = "age1pq1a7d38hxp2mvmw70tvvfp49sfqpyfhwjx5r54f95haqwn3z3k6mcsykluz3n2y9tsg88kvcgwxajr0q2jd4x7qf7ad9hh2g7vlac3ry4e8puyrqmr277pkxqa85cy84axzgv7cxqxu8pm6zx8ap3g0xt6rdrhs6f5vux3qace5hs4sxgvrjyz8tg6lsgnpzjcempvlgfgn59ygt4lugduacf66dxprxducay5tvw27wtgz7d4q9cv9m5vxfu79dehr3rxgkzhpc4j6hr5jat4vsvkyykssecwmsycgawnqyxwf3nj8dwh53wvequphaekr0sdw5y6chzaz33l0jsxw4mmruv2k4s5q8xa2e5f0ytgwacpyvv3npzumq5c4ptdh6w8400zr7xstd3fkztvxgva4eeqkmrn96pay2qzxdmvxfzs02euf7uktqy0fnzz7xc66jqqtk995ps9t8qw8dqkw89zkcxd9rjrcas22rj9rnc5ft8thqr4y4kfl2jztl2fghm2fv8eyfatjvncqe959f3l8truzqk66wfgw8yt9rlkge96ywv7t38t4eak2fe50xkxkapuk7f632v34gc942u4tcxggkygqaq793nn8crumwgnpp5qgnhshtxtx4q3lcudcxk9zux80kwxwuz30xmmr0ruv5te7dpu3qt028t7dj9vqcs7hvjv56leskt6qlqdsmq7gyc93s2fhpa8dxxhckz2ycvldug4znu6f46pfxl3f23p4x6s0z52prz89vz65wu3hjemffn422g8ygtrj7mkxc2ktvep8zurjc3752fh6dfus6ndt8dmhx8tm5qtq5qsv5m49m09pglt6q8gda2x5aj2rjuvv8phhwnkdqnddgjq7ef3x95jwc5vtrgzdzwdj9wwxytx7l3nhvz8dp24esyzu79l5fznvzz9pr8rxvaxa9mv53esdg6vl3n82ed8rxr9ykcazwmd7pwfsk6r8rjfwal23xl7xfuup97qem5eyn0hsj759zrry3qqfsmk730yh6guqq46fs83pzj70ezvgghuyvqrss3cx5xa7ectwhxftsq8qtk7gz6jmy5dtqpywfz9uwqm9c40swumqc8dgaz525dhvce89js4q3w9y74vqgtyq5wxsdrgzu2td00lpvsy3962gu7yufzh5jmmnpu4jy9wr3v67q34z48kkrute8jh56fy8gywtm4pyavy8e7z20wugp9hz5wrvvp8qlz9t5rq8q9qqksl6a6kvpssps4cc5udhjgqvgftj66xsx6u4esc8ryaqnr2mwn0cz95ynqe04pzhemcyt2mnfcqq4yvuuc3p9jxdpdzv5c5yw73adsxyavpwvtn3cndk0c6xp5xtd7gtf94ntemwz50x55c673ae539mydv0rdm92v2jgn64yy40vwfu6dpawe83czpgdnk6peuxm9xv4evc4m99x32x7dtj5p3jpz2dv4vse948wqctvfup9lkvy6stgphpnpkqhlc30c9zgf7vu9n5rdkjq2cd30c2fqs6eka7s949xxg4m8ky9pdgqv8uqm78qqg8zdxcun9cv37zdwqezt2ccaquz5hehernz65yjjdx7gu3aykqlyyrdftv54xcahcuuw4sx5p48sqc9qqe3jw5zdnl08v8v3qpadsj3tq263xgr42f9awp6xv4hyf6jjfh53dwzq603mtlzvps3tqg3vzpr2xntexffajq3cc2dw28wsste4fr3zjg5jsx6jy5vqrqzv5dda0tzq078ywnw2l9hufu5ue25dvn0ewmtrlau9aatk2prr4sg3up2uwtf6mfwp7gx3vtdem42788dpgcddnwpdhqv4wvkn0jv53ct280pjn5pvage9wm3ul4aj8tqggvlu8kayqjc0htqqrjadwnkahfmtcnw629slwr7x8";
in
{
  "tailscale-lab.age".publicKeys = [ lab ];
  "tailscale-pi4b.age".publicKeys = [ lab ];
  "restic-password.age".publicKeys = [ lab ];
  "searx-secret.age".publicKeys = [ lab ];
  "rclone-config-filen.age".publicKeys = [ lab ];
  "companion_env.age".publicKeys = [ lab ];
  "invidious_extra_conf.age".publicKeys = [ lab ];
  "grafana-secret-key.age".publicKeys = [ lab ];
  "fw13-nix-signing.age".publicKeys = [ lab ];
  "forgejo-runner1-config.age".publicKeys = [ lab ];
  "forgejo-hermes-token.age".publicKeys = [ lab ];
  "hermes-dashboard-auth.age".publicKeys = [ lab ];
  "hermes-matrix-env.age".publicKeys = [ lab ];
  "attic-jwt-secret.age".publicKeys = [ lab ];
  "attic-token.age".publicKeys = [ lab ];
  "openbao-approle-fw13-role-id.age".publicKeys = [ lab ];
  "openbao-approle-fw13-secret-id.age".publicKeys = [ lab ];
  "openbao-seal-key.age".publicKeys = [ lab ];
  "mcphub-env.age".publicKeys = [ lab ];
  "papra-env.age".publicKeys = [ lab ];
}
