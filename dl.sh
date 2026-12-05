cd ~/eng/data
B=https://downloads.tatoeba.org/exports
curl -s -O $B/per_language/eng/eng_sentences.tsv.bz2
curl -s -O $B/per_language/ara/ara_sentences.tsv.bz2
curl -s -O $B/links.tar.bz2
echo TATOEBA_DONE
curl -s https://kaikki.org/dictionary/Arabic/kaikki.org-dictionary-Arabic.jsonl -o ar.jsonl
echo ARABIC_DONE
curl -s https://kaikki.org/dictionary/English/kaikki.org-dictionary-English.jsonl | grep -a '"lang_code": "ar"' > k0.jsonl
echo ENGLISH_DONE
