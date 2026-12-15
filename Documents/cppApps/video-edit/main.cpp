extern "C" {
#include <libavcodec/avcodec.h>
#include <libavformat/avformat.h>
#include <libavutil/imgutils.h>
#include <libswscale/swscale.h>
}

#include <SDL2/SDL.h>
#include <algorithm>
#include <cstdio>
#include <string>
#include <iostream>
#include <vector>
struct Rect {
    int x, y, w, h;
    bool contains(int px, int py) const {
        return px >= x && px <= x + w && py >= y && py <= y + h;
    }
};

struct PlayerState {
    bool running = true;
    bool playing = true;
    bool stopped = false;
    bool dragging_slider = false;

    double duration = 0.0;
    double position = 0.0;
};

struct VideoDecoder {
    AVFormatContext* fmt_ctx = nullptr;
    AVCodecContext* dec_ctx = nullptr;
    SwsContext* sws_ctx = nullptr;
    AVPacket* pkt = nullptr;
    AVFrame* frame = nullptr;
    AVFrame* rgba_frame = nullptr;
    uint8_t* rgba_buffer = nullptr;

    int video_stream_idx = -1;
    int width = 0;
    int height = 0;
    AVRational time_base{1, 1};
    bool has_frame = false;

    bool open(const std::string& path, double& out_duration) {
        if (avformat_open_input(&fmt_ctx, path.c_str(), nullptr, nullptr) < 0) {
            std::printf("No se pudo abrir el video: %s\n", path.c_str());
            return false;
        }
        if (avformat_find_stream_info(fmt_ctx, nullptr) < 0) {
            std::printf("No se pudo leer la informacion del stream\n");
            return false;
        }

        const AVCodec* codec = nullptr;
        video_stream_idx = av_find_best_stream(fmt_ctx, AVMEDIA_TYPE_VIDEO, -1, -1, &codec, 0);
        if (video_stream_idx < 0 || !codec) {
            std::printf("No se encontro stream de video\n");
            return false;
        }

        AVStream* stream = fmt_ctx->streams[video_stream_idx];
        time_base = stream->time_base;

        if (fmt_ctx->duration > 0) {
            out_duration = static_cast<double>(fmt_ctx->duration) / static_cast<double>(AV_TIME_BASE);
        } else if (stream->duration > 0) {
            out_duration = static_cast<double>(stream->duration) * av_q2d(time_base);
        } else {
            out_duration = 1.0;
        }

        dec_ctx = avcodec_alloc_context3(codec);
        if (!dec_ctx || avcodec_parameters_to_context(dec_ctx, stream->codecpar) < 0) {
            return false;
        }
        if (avcodec_open2(dec_ctx, codec, nullptr) < 0) {
            return false;
        }

        width = dec_ctx->width;
        height = dec_ctx->height;

        sws_ctx = sws_getContext(
            width, height, dec_ctx->pix_fmt,
            width, height, AV_PIX_FMT_RGBA,
            SWS_BILINEAR, nullptr, nullptr, nullptr
        );

        pkt = av_packet_alloc();
        frame = av_frame_alloc();
        rgba_frame = av_frame_alloc();

        int num_bytes = av_image_get_buffer_size(AV_PIX_FMT_RGBA, width, height, 1);
        rgba_buffer = static_cast<uint8_t*>(av_malloc(static_cast<size_t>(num_bytes)));
        av_image_fill_arrays(rgba_frame->data, rgba_frame->linesize, rgba_buffer, AV_PIX_FMT_RGBA, width, height, 1);

        return sws_ctx && pkt && frame && rgba_frame && rgba_buffer;
    }

    bool read_next_frame(double& out_pts_sec) {
        while (true) {
            int ret = avcodec_receive_frame(dec_ctx, frame);
            if (ret == 0) {
                int64_t ts = (frame->best_effort_timestamp != AV_NOPTS_VALUE)
                    ? frame->best_effort_timestamp
                    : frame->pts;
                if (ts != AV_NOPTS_VALUE) {
                    out_pts_sec = static_cast<double>(ts) * av_q2d(time_base);
                }

                sws_scale(
                    sws_ctx,
                    frame->data, frame->linesize,
                    0, height,
                    rgba_frame->data, rgba_frame->linesize
                );
                has_frame = true;
                return true;
            }

            if (ret != AVERROR(EAGAIN) && ret != AVERROR_EOF) {
                return false;
            }
            bool got_packet = false;
            while (av_read_frame(fmt_ctx, pkt) >= 0) {
                if (pkt->stream_index == video_stream_idx) {
                    avcodec_send_packet(dec_ctx, pkt);
                    av_packet_unref(pkt);
                    got_packet = true;
                    break;
                }
                av_packet_unref(pkt);
            }

            if (!got_packet) {
                avcodec_send_packet(dec_ctx, nullptr);
                ret = avcodec_receive_frame(dec_ctx, frame);
                if (ret == 0) {
                    sws_scale(
                        sws_ctx,
                        frame->data, frame->linesize,
                        0, height,
                        rgba_frame->data, rgba_frame->linesize
                    );
                    has_frame = true;
                    return true;
                }
                return false;
            }
        }
    }

    void seek_seconds(double target_sec) {
        if (!fmt_ctx || video_stream_idx < 0) return;
        target_sec = std::clamp(target_sec, 0.0, 1e9);
        int64_t ts = static_cast<int64_t>(target_sec / av_q2d(time_base));
        av_seek_frame(fmt_ctx, video_stream_idx, ts, AVSEEK_FLAG_BACKWARD);
        avcodec_flush_buffers(dec_ctx);
    }

    void close() {
        if (rgba_buffer) av_free(rgba_buffer);
        if (rgba_frame) av_frame_free(&rgba_frame);
        if (frame) av_frame_free(&frame);
        if (pkt) av_packet_free(&pkt);
        if (sws_ctx) sws_freeContext(sws_ctx);
        if (dec_ctx) avcodec_free_context(&dec_ctx);
        if (fmt_ctx) avformat_close_input(&fmt_ctx);
        rgba_buffer = nullptr;
        rgba_frame = nullptr;
        frame = nullptr;
        pkt = nullptr;
        sws_ctx = nullptr;
        dec_ctx = nullptr;
        fmt_ctx = nullptr;
        has_frame = false;
    }
};
struct range_time {
  int start ;
  int end ;
  int width;
};
int main(int argc, char* argv[]) {
    std::string video_path;
    if (argc >= 2) {
        video_path = argv[1]; // Ej.: "mivideo.mp4" o "videos/mivideo.mp4"
    } else {
        std::printf("Uso: %s <ruta_del_video>\nEjemplo: %s mivideo.mp4\n", argv[0], argv[0]);
        return 1;
    }
    std::printf("Cargando video: %s\n", video_path.c_str());

    PlayerState st;
    VideoDecoder dec;
    if (!dec.open(video_path, st.duration)) {
        dec.close();
        return 1;
    }

    if (SDL_Init(SDL_INIT_VIDEO | SDL_INIT_AUDIO) != 0) {
        std::printf("SDL_Init error: %s\n", SDL_GetError());
        dec.close();
        return 1;
    }

    const int ctrl_h = 72;
    const int win_w = std::min(dec.width, 960);
    const int win_h = std::min(dec.height + ctrl_h, 600);

    SDL_Window* win = SDL_CreateWindow(
        "Reproductor SDL2",
        SDL_WINDOWPOS_CENTERED, SDL_WINDOWPOS_CENTERED,
        win_w, win_h, SDL_WINDOW_RESIZABLE
    );
    SDL_Renderer* ren = SDL_CreateRenderer(win, -1, SDL_RENDERER_ACCELERATED | SDL_RENDERER_PRESENTVSYNC);
    SDL_Texture* video_texture = SDL_CreateTexture(
        ren, SDL_PIXELFORMAT_ABGR8888, SDL_TEXTUREACCESS_STREAMING, dec.width, dec.height
    );

    auto decode_and_upload = [&]() {
        double pts_sec = st.position;
        if (dec.read_next_frame(pts_sec)) {
            if (!st.dragging_slider) {
                st.position = std::clamp(pts_sec, 0.0, st.duration);
            }
            SDL_UpdateTexture(video_texture, nullptr, dec.rgba_frame->data[0], dec.rgba_frame->linesize[0]);
            return true;
        }
        return false;
    };

    decode_and_upload();

    Uint64 last_ticks = SDL_GetPerformanceCounter();
    double frame_timer = 0.0;
    std::vector<range_time> list_mark;
    int dim_bar = win_h - ctrl_h;
    int posx = 20;
    while (st.running) {
        int cur_w = win_w, cur_h = win_h;
        SDL_GetWindowSize(win, &cur_w, &cur_h);

        int bar_y = cur_h - ctrl_h;
        Rect btn_play   { 16, bar_y + 18, 90, 36 };
        Rect btn_stop   { 116, bar_y + 18, 80, 36 };
        Rect slider_bar { 216, bar_y + 30, std::max(120, cur_w - 240), 12 };

        SDL_Event e;
        while (SDL_PollEvent(&e)) {
            if (e.type == SDL_QUIT) {
                st.running = false;
            } else if (e.type == SDL_KEYDOWN && e.key.repeat == 0) {
                if (e.key.keysym.sym == SDLK_j) {
                    std::cout << st.position << std::endl;
                    double progress = (st.duration > 0.0) ? std::clamp(st.position / st.duration, 0.0, 1.0) : 0.0;
                    int fill_w = static_cast<int>(progress * slider_bar.w);
                    int thumb_x = slider_bar.x + fill_w - 7;
                    range_time new_range{thumb_x, thumb_x, 10};
                    posx = thumb_x;
                    list_mark.push_back(new_range);
                } else if (e.key.keysym.sym == SDLK_u) {
                    st.stopped = false;
                    st.playing = true;
                    decode_and_upload();
                } else if (e.key.keysym.sym == SDLK_o) {
                    st.stopped = false;
                    st.playing = false;
                    decode_and_upload();
                } else if (e.key.keysym.sym == SDLK_c) {
                    double progress = (st.duration > 0.0) ? std::clamp(st.position / st.duration, 0.0, 1.0) : 0.0;
                    int fill_w = static_cast<int>(progress * slider_bar.w);
                    int thumb_x = slider_bar.x + fill_w - 7;
                    if (!list_mark.empty()) {
                        int width_range = thumb_x - posx;
                        list_mark.back() = {posx, thumb_x, width_range};
                    }
                } else if (e.key.keysym.sym == SDLK_SPACE) {
                    // Saltar al .start más cercano a la izquierda, evitando el .start actual
                    if (!list_mark.empty() && slider_bar.w > 0 && st.duration > 0.0) {
                        double progress = std::clamp(st.position / st.duration, 0.0, 1.0);
                        int cur_pos_px = slider_bar.x + static_cast<int>(progress * slider_bar.w);
                        const int margin_px = 2;

                        int target_start = -1;
                        for (const auto& rn : list_mark) {
                            if (rn.start < cur_pos_px - margin_px) {
                                if (target_start == -1 || rn.start > target_start) {
                                    target_start = rn.start;
                                }
                            }
                        }

                        if (target_start != -1) {
                            double ratio = static_cast<double>(target_start - slider_bar.x) /
                                           static_cast<double>(slider_bar.w);
                            double target_sec = std::clamp(ratio, 0.0, 1.0) * st.duration;
                            st.position = target_sec;
                            st.playing = false;
                            st.stopped = false;
                            dec.seek_seconds(target_sec);

                            // Avanzar hasta el frame más cercano a target_sec tras el keyframe
                            double pts_sec = target_sec;
                            for (int i = 0; i < 120; ++i) {
                                if (!dec.read_next_frame(pts_sec)) break;
                                if (pts_sec >= target_sec - 0.02) break;
                            }
                            SDL_UpdateTexture(video_texture, nullptr, dec.rgba_frame->data[0], dec.rgba_frame->linesize[0]);
                        }
                    }
                } else if (e.key.keysym.sym == SDLK_BACKSPACE) {
                    // Saltar al .start más cercano a la derecha, evitando el .start actual
                    if (!list_mark.empty() && slider_bar.w > 0 && st.duration > 0.0) {
                        double progress = std::clamp(st.position / st.duration, 0.0, 1.0);
                        int cur_pos_px = slider_bar.x + static_cast<int>(progress * slider_bar.w);
                        const int margin_px = 2;

                        int target_start = -1;
                        for (const auto& rn : list_mark) {
                            if (rn.start > cur_pos_px + margin_px) {
                                if (target_start == -1 || rn.start < target_start) {
                                    target_start = rn.start;
                                }
                            }
                        }

                        if (target_start != -1) {
                            double ratio = static_cast<double>(target_start - slider_bar.x) /
                                           static_cast<double>(slider_bar.w);
                            double target_sec = std::clamp(ratio, 0.0, 1.0) * st.duration;
                            st.position = target_sec;
                            st.playing = false;
                            st.stopped = false;
                            dec.seek_seconds(target_sec);

                            // Avanzar hasta el frame más cercano a target_sec tras el keyframe
                            double pts_sec = target_sec;
                            for (int i = 0; i < 120; ++i) {
                                if (!dec.read_next_frame(pts_sec)) break;
                                if (pts_sec >= target_sec - 0.02) break;
                            }
                            SDL_UpdateTexture(video_texture, nullptr, dec.rgba_frame->data[0], dec.rgba_frame->linesize[0]);
                        }
                    }
                }
            } else if (e.type == SDL_MOUSEBUTTONDOWN && e.button.button == SDL_BUTTON_LEFT) {
                int mx = e.button.x;
                int my = e.button.y;

                if (btn_play.contains(mx, my)) {
                    if (st.stopped) {
                        dec.seek_seconds(0.0);
                        st.position = 0.0;
                        st.stopped = false;
                        st.playing = true;
                        decode_and_upload();
                    } else {
                        st.playing = !st.playing;
                    }
                } else if (btn_stop.contains(mx, my)) {
                    st.playing = false;
                    st.stopped = true;
                    st.position = 0.0;
                    dec.seek_seconds(0.0);
                    decode_and_upload();
                } else if (slider_bar.contains(mx, my)) {
                    st.dragging_slider = true;
                    double ratio = static_cast<double>(mx - slider_bar.x) / static_cast<double>(slider_bar.w);
                    double target = std::clamp(ratio, 0.0, 1.0) * st.duration;
                    st.position = target;
                    dec.seek_seconds(target);
                    decode_and_upload();
                }
            } else if (e.type == SDL_MOUSEMOTION && st.dragging_slider) {
                int mx = e.motion.x;
                double ratio = static_cast<double>(mx - slider_bar.x) / static_cast<double>(slider_bar.w);
                double target = std::clamp(ratio, 0.0, 1.0) * st.duration;
                st.position = target;
                dec.seek_seconds(target);
                decode_and_upload();
            } else if (e.type == SDL_MOUSEBUTTONUP && e.button.button == SDL_BUTTON_LEFT) {
                if (st.dragging_slider) {
                    int mx = e.button.x;
                    double ratio = static_cast<double>(mx - slider_bar.x) / static_cast<double>(slider_bar.w);
                    double target = std::clamp(ratio, 0.0, 1.0) * st.duration;
                    st.dragging_slider = false;
                    st.position = target;
                    dec.seek_seconds(target);
                    decode_and_upload();
                }
            }
        }

        Uint64 now_ticks = SDL_GetPerformanceCounter();
        double dt = static_cast<double>(now_ticks - last_ticks) / static_cast<double>(SDL_GetPerformanceFrequency());
        last_ticks = now_ticks;
        if (st.playing && !st.stopped && !st.dragging_slider) {
            frame_timer += dt;
            double fps = (dec.dec_ctx->framerate.num > 0 && dec.dec_ctx->framerate.den > 0)
                ? av_q2d(dec.dec_ctx->framerate)
                : 30.0;
            double frame_interval = 1.0 / std::max(1.0, fps);

            while (frame_timer >= frame_interval && st.playing) {
                frame_timer -= frame_interval;
                if (!decode_and_upload()) {
                    st.playing = false;
                    st.position = st.duration;
                    break;
                }
            }
        }

        SDL_SetRenderDrawColor(ren, 20, 22, 26, 255);
        SDL_RenderClear(ren);

        SDL_Rect video_rect { 0, 0, cur_w, std::max(0, bar_y) };
        SDL_SetRenderDrawColor(ren, 10, 10, 12, 255);
        SDL_RenderFillRect(ren, &video_rect);
        if (dec.has_frame && !st.stopped) {
            SDL_RenderCopy(ren, video_texture, nullptr, &video_rect);
        }

        SDL_Rect panel_rect { 0, bar_y, cur_w, ctrl_h };
        SDL_SetRenderDrawColor(ren, 34, 38, 46, 255);
        SDL_RenderFillRect(ren, &panel_rect);

        // Botón Play / Pause
        SDL_Rect r_play { btn_play.x, btn_play.y, btn_play.w, btn_play.h };
        if (st.playing && !st.stopped) {
            SDL_SetRenderDrawColor(ren, 210, 150, 40, 255);
        } else {
            SDL_SetRenderDrawColor(ren, 46, 160, 90, 255);
        }
        SDL_RenderFillRect(ren, &r_play);

        // Botón Stop
        SDL_Rect r_stop { btn_stop.x, btn_stop.y, btn_stop.w, btn_stop.h };
        SDL_SetRenderDrawColor(ren, 190, 55, 55, 255);
        SDL_RenderFillRect(ren, &r_stop);

        // Track + Fill + Thumb del slider
        SDL_Rect r_track { slider_bar.x, slider_bar.y, slider_bar.w, slider_bar.h };
        SDL_SetRenderDrawColor(ren, 70, 76, 88, 255);
        SDL_RenderFillRect(ren, &r_track);
        
        double progress = (st.duration > 0.0) ? std::clamp(st.position / st.duration, 0.0, 1.0) : 0.0;
        int fill_w = static_cast<int>(progress * slider_bar.w);
        SDL_Rect r_fill { slider_bar.x, slider_bar.y, fill_w, slider_bar.h };
        SDL_SetRenderDrawColor(ren, 64, 156, 255, 255);
        SDL_RenderFillRect(ren, &r_fill);

        int thumb_x = slider_bar.x + fill_w - 7;
        SDL_Rect r_thumb { thumb_x, slider_bar.y - 5, 14, slider_bar.h + 10 };
        SDL_SetRenderDrawColor(ren, 240, 244, 248, 255);
        SDL_RenderFillRect(ren, &r_thumb);
        
        for (auto rn : list_mark){
           
        SDL_Rect mark_range { rn.start , slider_bar.y, rn.width, slider_bar.h };
        SDL_SetRenderDrawColor(ren, 160, 160, 160, 255);
        SDL_RenderFillRect(ren, &mark_range);
        
        SDL_Rect mark_start { rn.start, slider_bar.y, 10, slider_bar.h };
        SDL_SetRenderDrawColor(ren, 199, 160, 160, 255);
        SDL_RenderFillRect(ren, &mark_start);
        
        SDL_Rect mark_end { rn.end, slider_bar.y, 10, slider_bar.h };
        SDL_SetRenderDrawColor(ren, 199, 160, 160, 255);
        SDL_RenderFillRect(ren, &mark_end);
        }


        SDL_RenderPresent(ren);
    }

    dec.close();
    SDL_DestroyTexture(video_texture);
    SDL_DestroyRenderer(ren);
    SDL_DestroyWindow(win);
    SDL_Quit();
    return 0;
}
