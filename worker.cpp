#include "whisper.h"
#include <cstdio>
#include <vector>
#include <string>
#include <algorithm>
#include <cstdint>
static void send(const std::string &s) {
    uint32_t n=s.size();
    fwrite(&n,4,1,stdout); fwrite(s.data(),1,n,stdout); fflush(stdout);
}
int main(int argc,char** argv) {
    if(argc!=3) return 1;
    auto cfg=whisper_context_default_params();
    cfg.use_gpu=std::string(argv[2])=="gpu"; cfg.flash_attn=true;
    auto ctx=whisper_init_from_file_with_params(argv[1],cfg);
    if(!ctx) return 2;
    send("ready");
    uint32_t h[5];
    while(fread(h,4,5,stdin)==5) {
        if(h[0]>16000*610 || h[1]>16 || h[2]>5 || h[2]<1) break;
        std::string lang(h[1],' ');
        std::vector<float> samples(h[0]);
        if(fread(lang.data(),1,h[1],stdin)!=h[1] || fread(samples.data(),4,h[0],stdin)!=h[0]) break;
        auto p=whisper_full_default_params(h[2]==1?WHISPER_SAMPLING_GREEDY:WHISPER_SAMPLING_BEAM_SEARCH);
        p.print_realtime=p.print_progress=p.print_timestamps=p.print_special=false;
        p.no_context=true; p.language=lang.c_str();p.translate=h[3]!=0;p.n_threads=4;
        p.greedy.best_of=h[2];p.beam_search.beam_size=h[2];p.suppress_nst=true;
        if(h[4] && h[0]<16000*27) {
            p.audio_ctx=std::min(1500,std::max(512,int((h[0]+16000*2+81919)/81920)*256));
            p.no_timestamps=true; p.single_segment=true;
        }
        if(whisper_full(ctx,p,samples.data(),samples.size())!=0) return 3;
        std::string result;
        for(int i=0;i<whisper_full_n_segments(ctx);++i) result+=whisper_full_get_segment_text(ctx,i);
        send(result);
    }
    whisper_free(ctx);
}
