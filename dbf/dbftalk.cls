%% dbftalk.cls – presentations of Digitale Barrierefreiheit e.V.
%% SPDX-License-Identifier: MIT
%%
%% The class draws the slides that the design system describes (repository design-system, page
%% docs/digital/praesentationen.md) and writes PDF files that people can use with a screen reader
%% (PDF/UA-1). The manual says how to use it (manual/handbuch.pdf in German, manual/manual.pdf in
%% English); sample/mustervortrag.pdf shows every layout. What it shares with the class for
%% documents, dbfdoc, is in dbfcommon.sty.
%%
%% Layout of this file:
%%   1  Beginning                     7  Slides with content
%%   2  Options and base class        8  Text, lists and code
%%   3  Measures and colours          9  Pictures
%%   4  Type                         10  Comparisons
%%   5  Words and drawings           11  Tables and charts
%%   6  Slides                       12  Title, parts and other slides on navy
%%                                   13  Names in two languages
%%
%% The base is ltx-talk, the class for tagged presentations from the LaTeX team. It makes a page from
%% every frame and opens the structure for it. What stands on the page is up to this class: it builds
%% boxes in the order for screen readers and puts each of them in its place. The numbers for places,
%% sizes and colours come from the design system (dbftalk-tokens.tex).
%%
%% The author does not choose a layout. The commands are those of dbfdoc, and what stands on a slide
%% decides how it looks: with \image, for example, the text takes the left half.

\NeedsTeXFormat{LaTeX2e}[2025-11-01]
\ProvidesExplClass {dbftalk} {2026-12-25} {0.2.1} {Presentations of Digitale Barrierefreiheit e.V.}

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 1  Beginning
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

\tl_const:Nn \c_dbf_class_tl { dbftalk }
\RequirePackage { dbfstart }

\msg_new:nnnn { dbftalk } { latex-too-old }
  { This~class~needs~LaTeX~of~June~2026~or~newer. }
  { Update~your~TeX~distribution.~The~class~dbfdoc,~for~documents,~also~works~with~older~versions. }
\IfFormatAtLeastF { 2026-06-01 } { \msg_fatal:nn { dbftalk } { latex-too-old } }

\dbf_load_lua:n { dbftalk.lua }

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 2  Options and base class
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Dark slides are for people in the audience who need them, and for dark rooms where white dazzles. A
% talk is light or dark from its first slide to its last.
%
% The title slide, a new part and a quotation show the ring of the logo. In the look "lines" the dots and
% stripes of the logo take its place, line by line. All other slides are the same in both looks.
\bool_new:N \l_dbf_dark_bool
\tl_new:N \l_dbf_look_tl
\keys_define:nn { dbftalk }
  {
    dark .bool_set:N = \l_dbf_dark_bool ,
    dark .usage:n = load ,
    look .choices:nn = { ring , lines } { \tl_set_eq:NN \l_dbf_look_tl \l_keys_choice_tl } ,
    look .initial:n = ring ,
    look .usage:n = load ,
  }
\ProcessKeyOptions [ dbftalk ]

% The design system wants no animations. The mode "handout" shows every slide at once, on one page: so
% the number of a slide is also the number of its page.
\PassOptionsToClass { mode = handout } { ltx-talk }
\PassOptionsToPackage { fleqn } { amsmath }   % formulas begin at the left margin, like everything else
\LoadClass { ltx-talk } [ 2026-12-16 ]
\RequirePackage { array }
\RequirePackage { tabularx }
\RequirePackage { dbfcommon }

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 3  Measures and colours
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% The file has the measures of the slides as tokens and the colours of light and dark slides. A colour
% takes the name of its role, such as dbf-text, so that the author can use it on every slide.
\cs_new_protected:Npn \dbfslidecolor #1#2#3 % light or dark, name, value
  {
    \str_if_eq:eeT {#1} { \bool_if:NTF \l_dbf_dark_bool { dark } { light } }
      { \definecolor { dbf-#2 } { HTML } {#3} }
  }
\ExplSyntaxOff
\input { dbftalk-tokens.tex }
\ExplSyntaxOn
\cs_new:Npn \dbf_slide:n #1 { \prop_item:Ne \g_dbf_token_prop { slide.#1 } }
\DeclareColor { structure } { dbf-heading }
\DeclareColor { alert } { dbf-heading }

% On navy, the names of the roles stand for other colours.
\cs_new_protected:Npn \dbf_stage_colors:
  {
    \clist_map_inline:nn { text , heading , text-muted , ornament } { \colorlet { dbf-##1 } { dbf-stage-##1 } }
    \colorlet { dbf-marker } { dbf-emphasis-marker }
    \hypersetup { allcolors = dbf-stage-text }
    \color { dbf-text }
  }

% A slide is 960 points wide and 540 high, as in PowerPoint, so the numbers of the design system hold
% as they are. Captions may lie on the lower eighth: only the foot stands there.
\dim_set:Nn \l_dbf_page_width_dim { \dbf_slide:n { width } }
\dim_set:Nn \l_dbf_page_height_dim { \dbf_slide:n { height } }
\dim_set:Nn \l_dbf_top_dim { \dbf_slide:n { places.body } }
\dim_set:Nn \l_dbf_overrun_dim { 1bp }   % many programs would show a white line at the edge
\cs_new:Npn \dbf_text_left: { \dbf_slide:n { margin } }
\dim_const:Nn \c_dbf_width_dim { \dbf_slide:n { right } - \dbf_slide:n { margin } }
\exp_args:Ne \geometry
  {
    paperwidth = \dim_use:N \l_dbf_page_width_dim ,
    paperheight = \dim_use:N \l_dbf_page_height_dim ,
    left = \dbf_text_left: , right = \dim_eval:n { \l_dbf_page_width_dim - \dbf_slide:n { right } } ,
    top = \dim_use:N \l_dbf_top_dim , bottom = \dim_eval:n { \l_dbf_page_height_dim - \dbf_slide:n { captions } } ,
    headheight = 0pt , headsep = 0pt , footskip = 0pt ,
  }
\pagestyle { plain }   % without anything: the class puts the foot in its place itself

\hypersetup { pdfpagelayout = SinglePage , pdfstartview = Fit , pdfview = Fit , bookmarksopenlevel = 2 }

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 4  Type
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

\dim_set:Nn \l_dbf_base_dim { \dbf_slide:n { size.body } }
\dim_set:Nn \l_dbf_line_dim { \dbf_slide:n { line.body } \l_dbf_base_dim }
\cs_new:Npn \dbf_paragraph_skip: { 8bp }

% Sizes and line heights have their names from the design system. They are those of a browser, which puts
% the letters in the middle of their line. Inter is 1.21 em high, of which 0.96875 em are above the baseline.
% \l_dbf_first_height_dim tells Lua where the first line of the next paragraph has to stand.
\cs_new:Npn \dbf_baseline:nn #1#2 % size, line height
  { \fp_to_dim:n { \dbf_slide:n { size.#1 } * ( ( \dbf_slide:n { line.#2 } - 1.21 ) / 2 + .96875 ) } }
\cs_new:Npn \dbf_leading:nn #1#2 { \fp_to_dim:n { \dbf_slide:n { size.#1 } * \dbf_slide:n { line.#2 } } }
\cs_new_protected:Npn \dbf_type:nn #1#2
  {
    \fontsize { \dim_eval:n { \dbf_slide:n { size.#1 } } } { \dbf_leading:nn {#1} {#2} } \selectfont
    \dim_set:Nn \l_dbf_first_height_dim { \dbf_baseline:nn {#1} {#2} }
  }

% On slides there is Inter in two weights, Regular and Bold (decision D-002: never Facit). Large words
% have the forms for text, too, because PowerPoint knows no others.
% With tighter letters, the spaces between the words are tighter, too.
\cs_new_protected:Npn \dbf_slide_font:Nnnn #1#2#3#4 % command, weight, letter spacing in percent, word space
  {
    #1 { Inter-#2 }
      [
        Extension = .otf , UprightFont = * ,
        ItalicFont = \str_if_eq:nnTF {#2} { Regular } { Inter-Italic } { *Italic } ,
        BoldFont = Inter-Bold , BoldItalicFont = Inter-BoldItalic ,
        Ligatures = { CommonOff , TeX } , LetterSpace = #3 , WordSpace = { #4 , 0 , 0 } ,
        RawFeature = { \c_dbf_inter_features_tl }
      ]
  }
\dbf_slide_font:Nnnn \setmainfont { Regular } { 0 } { 1 }
\dbf_slide_font:Nnnn \setsansfont { Regular } { 0 } { 1 }
\dbf_slide_font:Nnnn { \newfontfamily \dbfheadingfont } { Bold } { -2.2 } { .907 }
\dbf_slide_font:Nnnn { \newfontfamily \dbf_number_font: } { Bold } { -4 } { 1 }
\dbf_slide_font:Nnnn { \newfontfamily \dbf_figure_font: } { Bold } { -4.5 } { .62 }
\dbf_code_fonts:nnn { 1 } { .98 } { Bold }
\setmathfont { NewCMSansMath-Regular.otf } [ Scale = 1.1 ]
\AtBeginDocument { \dim_zero:N \mathindent }
% LaTeX also loads its old fonts for maths, which nothing uses. They only have the sizes of documents.
\DeclareFontShape { OML } { cmm } { m } { it } { <-> cmmi10 } { }
\DeclareFontShape { OMS } { cmsy } { m } { n } { <-> cmsy10 } { }
\DeclareFontShape { OMX } { cmex } { m } { n } { <-> cmex10 } { }

% The size commands of LaTeX. Nothing is smaller than 20 points.
\cs_new_protected:Npn \dbf_display_skips:
  {
    \abovedisplayskip = 24bp \scan_stop:
    \belowdisplayskip = 28bp \scan_stop:
    \abovedisplayshortskip = \abovedisplayskip
    \belowdisplayshortskip = \belowdisplayskip
  }
\cs_new_protected:Npn \dbf_set_size:Nnn #1#2#3 % command, size, line height
  {
    \cs_set_protected:Npe #1
      {
        \exp_not:n { \@setfontsize #1 }
          { \dim_eval:n { \dbf_slide:n { size.#2 } } } { \dbf_leading:nn {#2} {#3} }
        \exp_not:N \dbf_display_skips:
      }
  }
\dbf_set_size:Nnn \normalsize { body } { body }
\dbf_set_size:Nnn \small { label } { body }
\tl_map_inline:nn { \footnotesize \scriptsize \tiny } { \dbf_set_size:Nnn #1 { small } { source } }
\tl_map_inline:nn { \large \Large } { \dbf_set_size:Nnn #1 { title } { title } }
\tl_map_inline:nn { \LARGE \huge } { \dbf_set_size:Nnn #1 { large } { statement } }
\dbf_set_size:Nnn \Huge { huge } { talk }
\normalsize
\color { dbf-text }

% Links have a line that is .06 em thick, so that one sees it from the last row. The lines are short, so an
% address breaks at a hyphen only if there is no slash.
\tl_set:Nn \l_dbf_underline_depth_tl { .2em }
\int_set:Nn \l_dbf_address_penalty_int { 5000 }

% Words are not hyphenated. A long word may only break at a hyphen that the author has typed.
\hyphenpenalty = 10000 \scan_stop:
\exhyphenpenalty = 100 \scan_stop:
\pretolerance = -1 \scan_stop:   % weigh all places for a break from the start
\tolerance = 9999 \scan_stop:
\emergencystretch = 2em \scan_stop:
\hbadness = 10000 \scan_stop:
\vbadness = 10000 \scan_stop:

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 5  Words and drawings
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Words at a place. The place is that of the box in the drawings of the design system, whose lines are
% as high as the line height says.
\box_new:N \l_dbf_words_box
\dim_new:N \g_dbf_end_dim   % where the last words end
\cs_new_protected:Npn \dbf_words:nnnnnn #1#2#3#4#5#6 % x, y, width, size, line height, words
  {
    \dbf_words_set:Nnnnn \l_dbf_words_box {#3} {#4} {#5} {#6}
    \dim_gset:Nn \g_dbf_end_dim { #2 + \box_ht_plus_dp:N \l_dbf_words_box }
    \dbf_place:nnn {#1} {#2} { \box_use_drop:N \l_dbf_words_box }
  }
\cs_new_protected:Npn \dbf_words_set:Nnnnn #1#2#3#4#5 % box, width, size, line height, words
  { \dbf_box_set:Nnn #1 {#2} { \skip_zero:N \parskip \dbf_type:nn {#3} {#4} #5 } }

% Words below others may have more lines than their place has room for. Then they move up, but never into
% the words above them. If that is not enough, there is a warning.
\msg_new:nnnn { dbftalk } { too-full }
  { The~slide~"#1"~is~too~full,~by~#2~points. }
  { Shorten~the~text~or~make~two~slides.~The~type~does~not~get~smaller,~because~people~in~the~last~row~have~to~read~it. }
\cs_generate_variant:Nn \msg_warning:nnnn { nnVe }
\dim_const:Nn \c_dbf_least_gap_dim { 4bp }
\cs_new_protected:Npn \dbf_place_below:Nnnn #1#2#3#4 % box, x, y, where it has to end
  {
    \dim_set:Nn \l_tmpa_dim
      {
        \dim_max:nn { \g_dbf_end_dim + \c_dbf_least_gap_dim }
          { \dim_min:nn {#3} { #4 - \box_ht_plus_dp:N #1 } }
      }
    \dim_gset:Nn \g_dbf_end_dim { \l_tmpa_dim + \box_ht_plus_dp:N #1 }
    \dbf_place:nnn {#2} { \l_tmpa_dim } { \box_use_drop:N #1 }
  }
\cs_new_protected:Npn \dbf_check_room:nn #1#2 % where the words end, where they have to end
  {
    \dim_compare:nNnT {#1} > { #2 + .5bp }
      {
        \msg_warning:nnVe { dbftalk } { too-full } \l_dbf_slide_title_tl
          { \fp_eval:n { ceil ( \dim_to_decimal_in_bp:n { #1 - ( #2 ) } ) } }
      }
  }
% One paragraph with a tag of its own.
\cs_new_protected:Npn \dbf_tagged:nn #1#2 % keys, words
  {
    \tag_struct_begin:n {#1}
    \tagpdfparaOff
    \noindent \dbf_mc:n {#2} \par
    \tagpdfparaOn
    \tag_struct_end:
  }

% A space between words that belong together but stand in different places. Only screen readers notice it.
\cs_new_protected:Npn \dbf_spoken_space: { \hbox_to_zero:n { \char 32 \scan_stop: \hss } }

% A title: its lines are balanced and start exactly one below the other.
\int_new:N \g_dbf_lines_int   % how many lines the last title has
\cs_new_protected:Npn \dbf_title:nn #1#2 % tag, words
  {
    \dbf_balance:nn { \hsize } {#2}
    \tag_struct_begin:n { tag = #1 }
    \dbf_title_lines:n {#2}
    \tag_struct_end:
  }
\cs_new_protected:Npn \dbf_title_lines:n #1
  {
    \tagpdfparaOff
    \group_begin:
      \dbf_heading_paragraph:n { \hsize - \l_dbf_balanced_dim }
      \noindent \dbf_mc:n {#1} \par
      \int_gset:Nn \g_dbf_lines_int { \prevgraf }
    \group_end:
    \tagpdfparaOn
  }

% The first of several sizes in which some words need at most a given number of lines.
\msg_new:nnnn { dbftalk } { too-long }
  { The~words~"#1"~do~not~fit~into~#2~lines. }
  {
    Shorten~them,~or~type~a~hyphen~into~a~very~long~word.~The~class~has~taken~the~smallest~size~already~that~
    people~in~the~last~row~can~read.
  }
\cs_new_protected:Npn \dbf_large_type:nnn #1#2#3 % pairs of a size and a number of lines, line height, words
  {
    \SuspendTagging { \dbf_large_type:nnn }
    \bool_set_false:N \l_dbf_ties_bool
    \int_set:Nn \l_dbf_heading_hyphen_int { 10000 }
    \clist_map_inline:nn {#1}
      {
        \dbf_large_type_try:nnnn ##1 {#2} {#3}
        \bool_if:NT \g_dbf_fits_bool { \clist_map_break: }
      }
    \ResumeTagging { \dbf_large_type:nnn }
    \bool_if:NF \g_dbf_fits_bool
      {
        \dbf_plain_text:n {#3}
        \msg_warning:nnVe { dbftalk } { too-long } \l_dbf_plain_tl
          { \exp_last_unbraced:Ne \use_ii:nn { \clist_item:nn {#1} { -1 } } }
      }
  }
\dim_new:N \g_dbf_large_dim   % the size that the class has taken
\cs_new_protected:Npn \dbf_large_type_try:nnnn #1#2#3#4 % size, number of lines, line height, words
  {
    \dbf_type:nn {#1} {#3}
    \dim_gset:Nn \g_dbf_large_dim { \dbf_slide:n { size.#1 } }
    \dbf_try:nn { \hsize } {#4}
    \int_compare:nNnT \g_dbf_trial_lines_int > {#2} { \bool_gset_false:N \g_dbf_fits_bool }
  }

% A title in large type that ends at a lower edge and grows upwards.
\dim_new:N \g_dbf_below_dim   % from the last baseline to the end of its line
\cs_new_protected:Npn \dbf_keep_below: { \dim_gset:Nn \g_dbf_below_dim { \baselineskip - \l_dbf_first_height_dim } }
\cs_new_protected:Npn \dbf_words_above:nnnnnnn #1#2#3#4#5#6#7
    % x, width, lower edge, sizes, line height, tag, words
  {
    \dbf_box_set:Nnn \l_dbf_words_box {#2}
      {
        \skip_zero:N \parskip
        \dbfheadingfont \color { dbf-heading }
        \dbf_large_type:nnn {#4} {#5} {#7}
        \dbf_title:nn {#6} {#7}
        \dbf_keep_below:
      }
    \dim_gset:Nn \g_dbf_end_dim {#3}
    \dbf_place:nnn {#1} { #3 - \g_dbf_below_dim - \box_ht:N \l_dbf_words_box } { \box_use_drop:N \l_dbf_words_box }
  }
\cs_generate_variant:Nn \dbf_words_above:nnnnnnn { nnnnnnV }

% Words beside a stripe: the middle of their lines is the middle of the stripe.
\cs_new:Npn \dbf_beside_top:n #1 { #1 - ( \g_dbf_below_dim + \box_ht:N \l_dbf_words_box ) / 2 }
\cs_new_protected:Npn \dbf_words_beside:nnnnnn #1#2#3#4#5#6 % x, middle, width, size, line height, words
  {
    \dbf_words_set:Nnnnn \l_dbf_words_box {#3} {#4} {#5} { \dbf_keep_below: #6 }
    \dim_gset:Nn \g_dbf_end_dim { \dbf_beside_top:n {#2} + \box_ht_plus_dp:N \l_dbf_words_box }
    \dbf_place:nnn {#1} { \dbf_beside_top:n {#2} } { \box_use_drop:N \l_dbf_words_box }
  }

% Drawings behind the words, measured from the top left corner like the words. They are artifacts.
\cs_new_protected:Npn \dbf_draw:nnn #1#2#3 % x, y of the upper edge, drawing
  { \put ( \dim_eval:n {#1} , \dim_eval:n { 0pt - ( #2 ) } ) { \raisebox { -\height } {#3} } }
\cs_new_protected:Npn \dbf_draw_ring:nn #1#2 % name of the ring, names of the colours of its segments
  {
    \dbf_draw:nnn
      { \dbf_slide:n { rings.#1.cx } - \dbf_slide:n { rings.#1.d } / 2 }
      { \dbf_slide:n { rings.#1.cy } - \dbf_slide:n { rings.#1.d } / 2 }
      { \dbf_ring:nn { \dbf_slide:n { rings.#1.d } } { dbf-stage-\clist_item:en {#2} { \l_dbf_segment_int } } }
  }
% A stripe that runs in from the left edge of the slide and ends round.
\cs_new_protected:Npn \dbf_draw_stripe:nnnnn #1#2#3#4#5 % colour, x, y, width, height
  { \color {#1} \dbf_draw:nnn {#2} {#3} { \reflectbox { \dbf_stripe:nn {#4} {#5} } } }
% The same on navy, beside words.
\cs_new_protected:Npn \dbf_draw_stage_stripe:nnnn #1#2#3#4 % name of its colour, width, height, middle
  {
    \dbf_draw_stripe:nnnnn { dbf-stage-#1 } { -\l_dbf_overrun_dim } { #4 - ( #3 ) / 2 }
      { #2 + \l_dbf_overrun_dim } {#3}
  }
% The dots and stripes of the logo, like the lines of a list. The files count the stripes from the upper one.
\cs_new_protected:Npn \dbf_draw_dots_and_stripes:
  {
    \dbf_draw_piece:nn { dots } { dots }
    \int_step_inline:nn { 3 }
      { \dbf_draw_piece:nn { \clist_item:en { \dbf_slide:n { lines.motif.fills } } {##1} } { stripe-##1 } }
  }
\cs_new_protected:Npn \dbf_draw_piece:nn #1#2 % name of its colour, file
  {
    \color { dbf-stage-#1 }
    \dbf_background_picture:nnnn { \dbf_slide:n { lines.motif.x } } { \dbf_slide:n { lines.motif.y } }
      { width = \dbf_slide:n { lines.motif.w } } { motifs/#2 }
  }

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 6  Slides
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Every slide is a frame of ltx-talk with one page. Text between two slides would get lost behind them.
\NewEnvironmentCopy { dbf@frame } { frame }
\msg_new:nnnn { dbftalk } { stray-text }
  { There~is~text~between~two~slides. }
  { Everything~that~people~shall~see~stands~in~a~frame. }
\msg_new:nnnn { dbftalk } { nested-slide }
  { There~is~a~slide~inside~the~slide~#1. }
  {
    \token_to_str:N \maketitle,~\token_to_str:N \section,~\token_to_str:N \keyfigure,~\token_to_str:N \closing \
    and~pullquote~make~slides~of~their~own.~They~stand~between~two~frames.
  }
\tl_new:N \g_dbf_ground_tl   % the colour behind the slide, or nothing on white
\bool_new:N \l_dbf_slide_bool
\cs_new_protected:Npn \dbf_new_slide:n #1
  {
    \bool_if:NTF \l_dbf_slide_bool
      { \msg_error:nne { dbftalk } { nested-slide } { \theframe } }
      {
        \bool_lazy_or:nnT { ! \mode_if_vertical_p: } { ! \dim_compare_p:nNn \pagetotal = { 0pt } }
          { \msg_error:nn { dbftalk } { stray-text } \clearpage }
        \tl_gset:Ne \g_dbf_ground_tl { \bool_if:NT \l_dbf_dark_bool { dbf-background } }
        \seq_gclear:N \g_dbf_source_seq
        \begin { dbf@frame } [ vertical-alignment = top ]
          \bool_set_true:N \l_dbf_slide_bool
          #1
        \end { dbf@frame }
      }
  }
\cs_new_protected:Npn \dbf_new_stage:n #1 % the same on navy
  {
    \dbf_new_slide:n
      {
        \tl_gset:Nn \g_dbf_ground_tl { dbf-stage-background }
        \dbf_background:n { \dbf_stage_colors: }
        \dbf_stage_colors:
        #1
      }
  }
\AddToHook { shipout/background } [ dbftalk ]
  {
    \tl_if_empty:NF \g_dbf_ground_tl
      { \dbf_area:nnnnn { \g_dbf_ground_tl } { 0pt } { 0pt } { \l_dbf_page_width_dim } { \l_dbf_page_height_dim } }
  }

% \begin{frame}[part={…}, label=…, interpreter]{Title}. Above the title stands the part of the talk; the
% option writes something else there, or nothing. With "interpreter", the right third stays free for the
% picture of a person who interprets into sign language.
\tl_new:N \g_dbf_part_tl    % "Teil 2: …", nothing before the first part and after the closing slide
\tl_new:N \l_dbf_part_tl
\tl_new:N \l_dbf_label_tl
\bool_new:N \l_dbf_interpreter_bool
\keys_define:nn { dbftalk / slide }
  {
    part .tl_set:N = \l_dbf_part_tl ,
    label .tl_set:N = \l_dbf_label_tl ,
    interpreter .bool_set:N = \l_dbf_interpreter_bool ,
  }
\cs_new_protected:Npn \dbf_slide_keys:n #1
  {
    \tl_set_eq:NN \l_dbf_part_tl \g_dbf_part_tl
    \tl_clear:N \l_dbf_label_tl
    \bool_set_false:N \l_dbf_interpreter_bool
    \keys_set:nn { dbftalk / slide } {#1}
  }

% The title of a slide is its bookmark, and a label refers to the number of the slide.
\msg_new:nnnn { dbftalk } { no-slide-title }
  { The~slide~#1~has~no~title. }
  {
    Write~it~into~the~braces~behind~the~beginning:~\token_to_str:N \begin
    \c_left_brace_str frame\c_right_brace_str \c_left_brace_str Title\c_right_brace_str .~Screen~readers~say~it~first.
  }
\msg_new:nnnn { dbftalk } { same-title }
  { The~slides~#1~and~#2~have~the~same~title,~"#3". }
  { Screen~readers~say~the~title~when~somebody~goes~to~a~slide.~With~a~title~of~its~own,~people~know~where~they~are. }
\cs_generate_variant:Nn \msg_warning:nnnnn { nnVeV }
\prop_new:N \g_dbf_titles_prop
\tl_new:N \l_dbf_slide_title_tl
\cs_new_protected:Npn \dbf_register_slide:nn #1#2 % level of the bookmark, title
  {
    \dbf_plain_text:n {#2}
    \tl_set_eq:NN \l_dbf_slide_title_tl \l_dbf_plain_tl
    \tl_if_blank:VTF \l_dbf_plain_tl
      { \msg_error:nne { dbftalk } { no-slide-title } { \theframe } }
      {
        \prop_get:NVNTF \g_dbf_titles_prop \l_dbf_plain_tl \l_tmpa_tl
          { \msg_warning:nnVeV { dbftalk } { same-title } \l_tmpa_tl { \theframe } \l_dbf_plain_tl }
          { \prop_gput:NVe \g_dbf_titles_prop \l_dbf_plain_tl { \theframe } }
        \use:e
          { \exp_not:N \bookmark [ dest = slide.\theframe , level = #1 ] { \exp_not:V \l_dbf_plain_tl } }
      }
    \cs_gset_nopar:Npe \@currentlabel { \theframe }   % also for a label behind \section or \keyfigure
    \cs_gset_nopar:Npn \@currentcounter { frame }
    \MakeLinkTarget * { slide.\theframe }
    \tl_if_empty:NF \l_dbf_label_tl { \exp_args:NV \label \l_dbf_label_tl }
  }
% The title slide, the parts and the closing slide have headings of the first level, all other slides those of
% the second one. PDF/UA wants the first level to come first.
\msg_new:nnnn { dbftalk } { no-title-slide }
  { The~talk~has~no~title~slide. }
  { Write~\token_to_str:N \maketitle \ in~front~of~the~first~slide.~Its~title~is~the~first~heading~of~the~talk. }
\bool_new:N \g_dbf_opened_bool   % the talk has a heading of the first level
\cs_new_protected:Npn \dbf_register_content:n #1 % title
  {
    \bool_if:NF \g_dbf_opened_bool
      {
        \msg_error:nn { dbftalk } { no-title-slide }
        \bool_gset_true:N \g_dbf_opened_bool
      }
    \dbf_register_slide:nn { \tl_if_empty:NTF \g_dbf_part_tl { 1 } { 2 } } {#1}
  }
\cs_new_protected:Npn \dbf_register_opening:n #1
  {
    \bool_gset_true:N \g_dbf_opened_bool
    \dbf_register_slide:nn { 1 } {#1}
  }
\cs_generate_variant:Nn \dbf_register_opening:n { V }
\RenewDocumentCommand \frametitle { D <> { all } o m } { }
\RenewDocumentCommand \framesubtitle { D <> { all } o m } { }

% "3 von 13" at the foot; the total is known from the last run. The name of the association beside it is
% an artifact: nobody wants to hear it on every slide.
\cs_new:Npn \dbf_slide_count:
  {
    \theframe
    \int_compare:nNnF { \@totalframes } < \c@frame { ~ \dbftalkofname \c_space_tl \@totalframes }
  }
\cs_new_protected:Npn \dbf_slide_number:
  {
    \dbf_words:nnnnnn { \dbf_text_left: } { \dbf_slide:n { places.footer } } { 200bp } { small } { single }
      { \color { dbf-text-muted } \dbf_tagged:nn { tag = P } { \dbf_slide_count: } }
  }
\cs_new_protected:Npn \dbf_slide_foot:
  {
    \dbf_slide_number:
    \SuspendTagging { \dbf_slide_foot: }
    \hbox_set:Nn \l_tmpa_box { \dbf_type:nn { small } { single } \dbf_slide_count: }
    \ResumeTagging { \dbf_slide_foot: }
    \exp_args:Ne \dbf_draw_association:n
      { \dim_max:nn { \dbf_slide:n { footer } } { \box_wd:N \l_tmpa_box + 14bp } }
  }
\cs_new_protected:Npn \dbf_draw_association:n #1 % distance from the left margin
  {
    \dbf_background:n
      {
        \put
          (
            \dim_eval:n { \dbf_text_left: + #1 } ,
            \dim_eval:n { -\dbf_slide:n { places.footer } - \dbf_baseline:nn { small } { single } }
          )
          {
            \normalfont \dbf_type:nn { small } { single }
            \color { dbf-text-muted } \c_dbf_association_tl
          }
      }
  }

% The name of a part returns in places for one line: there a line break in it is a space, and a label stays
% behind.
\cs_new_protected:Npn \dbf_repeated_name:
  {
    \cs_set_protected:Npn \\ { \unskip \space \ignorespaces }
    \cs_set_eq:NN \label \use_none:n
  }

% The part of the talk above the title, with a short stripe from the edge of the slide.
\msg_new:nnnn { dbftalk } { long-part }
  { The~words~"#1"~above~the~title~need~more~than~one~line. }
  { Give~the~part~a~short~name~for~this~place:~\token_to_str:N \section [short]\c_left_brace_str long\c_right_brace_str }
\cs_new_protected:Npn \dbf_slide_part:n #1 % width
  {
    \tl_if_empty:NF \l_dbf_part_tl
      {
        \dbf_background:n
          {
            \dbf_draw_stripe:nnnnn { dbf-ornament } { -\l_dbf_overrun_dim } { \dbf_slide:n { stripe.y } }
              { \dbf_slide:n { stripe.w } + \l_dbf_overrun_dim } { \dbf_slide:n { stripe.h } }
          }
        \dbf_words:nnnnnn { \dbf_text_left: } { \dbf_slide:n { places.part } } {#1} { small } { single }
          {
            \color { dbf-text-muted }
            \dbf_repeated_name:
            \dbf_tagged:nn { tag = P } { \l_dbf_part_tl }
            \int_gset:Nn \g_dbf_lines_int { \prevgraf }
          }
        \int_compare:nNnT \g_dbf_lines_int > 1
          {
            \dbf_plain_text:n { \l_dbf_part_tl }
            \msg_warning:nnV { dbftalk } { long-part } \l_dbf_plain_tl
          }
      }
  }

% Small print below the content: what a chart shows, the source, the caption of a picture. One line stands
% at a fixed place, more lines grow upwards from the place for captions.
\seq_new:N \g_dbf_source_seq
\dim_new:N \g_dbf_limit_dim   % where the content has to end
\cs_new_protected:Npn \dbf_add_source:n #1 { \tl_if_blank:nF {#1} { \seq_gput_right:Nn \g_dbf_source_seq {#1} } }
\cs_generate_variant:Nn \dbf_add_source:n { V }
\NewDocumentCommand \source { m } { \dbf_add_source:n {#1} \ignorespaces }
\cs_new_protected:Npn \dbf_slide_source:n #1 % width
  {
    \dim_gset:Nn \g_dbf_limit_dim { \dbf_slide:n { captions } }
    \seq_if_empty:NF \g_dbf_source_seq
      {
        \dbf_box_set:Nnn \l_dbf_words_box {#1}
          {
            \skip_zero:N \parskip
            \dbf_type:nn { small } { source }
            \color { dbf-text-muted }
            \seq_map_inline:Nn \g_dbf_source_seq { \dbf_tagged:nn { tag = P } {##1} }
          }
        \dim_gset:Nn \g_dbf_limit_dim
          {
            \dim_min:nn { \dbf_slide:n { places.source } }
              { \dbf_slide:n { captions } - \box_ht_plus_dp:N \l_dbf_words_box }
          }
        \dbf_place:nnn { \dbf_text_left: } { \g_dbf_limit_dim } { \box_use_drop:N \l_dbf_words_box }
      }
  }

% What does not belong on slides.
\msg_new:nnnn { dbftalk } { steps }
  { #1~has~no~effect:~the~class~shows~every~slide~at~once. }
  { There~are~no~animations~on~our~slides,~because~they~distract~from~what~somebody~says.~Make~two~slides. }
\RenewDocumentCommand \pause { o } { \msg_warning:nne { dbftalk } { steps } { \token_to_str:N \pause } }
\msg_new:nnnn { dbftalk } { slide-footnote }
  { There~are~no~footnotes~on~slides. }
  { Name~a~source~with~\token_to_str:N \source .~What~people~shall~read~later~belongs~in~a~document. }
\RenewDocumentCommand \dbf_lost_footnote: { o m } { \msg_error:nn { dbftalk } { slide-footnote } }
\cs_set_eq:NN \footnote \dbf_lost_footnote:
\cs_set_eq:NN \footnotetext \dbf_lost_footnote:

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 7  Slides with content
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% The width of the words: the whole slide, or what a picture or an interpreter leaves.
\dim_const:Nn \c_dbf_beside_picture_dim { \dbf_slide:n { widths.besidePicture } }
\dim_const:Nn \c_dbf_beside_interpreter_dim { \dbf_slide:n { widths.besideInterpreter } }
\dim_new:N \l_dbf_text_width_dim
\dim_new:N \l_dbf_text_top_dim
\bool_new:N \l_dbf_picture_bool   % the slide has a picture
\RenewDocumentEnvironment { frame } { D <> { all } O { } +m +b }
  {
    \group_begin:
      \dbf_slide_keys:n {#2}
      \tl_if_in:nnTF {#4} { \image } { \bool_set_true:N \l_dbf_picture_bool } { \bool_set_false:N \l_dbf_picture_bool }
      \regex_match:nnT { \c{begin} \{verbatim } {#4} { \msg_error:nn { dbftalk } { verbatim } }
      \dbf_content_slide:nn {#3} {#4}
    \group_end:
  }
  { }
% With a star, for slides with code: the body arrives as it was typed.
\msg_new:nnnn { dbftalk } { verbatim }
  { Code~needs~a~frame~with~a~star. }
  {
    Write~\token_to_str:N \begin\c_left_brace_str frame*\c_right_brace_str
    \c_left_brace_str Title\c_right_brace_str \ ...~\token_to_str:N \end\c_left_brace_str frame*\c_right_brace_str
  }
\RenewDocumentEnvironment { frame* } { D <> { all } O { } +m c }
  {
    \group_begin:
      \dbf_slide_keys:n {#2}
      \tl_set:Nn \l_tmpa_tl {#4}
      \regex_replace_all:nnN { \\begin\{verbatim\} .*? \\end\{verbatim\} } { } \l_tmpa_tl
      \exp_args:NnV \regex_match:nnTF { \\image \W } \l_tmpa_tl
        { \bool_set_true:N \l_dbf_picture_bool } { \bool_set_false:N \l_dbf_picture_bool }
      \dbf_content_slide:nn {#3} { \dbf_retokenize:n {#4} }
    \group_end:
  }
  { }
\cs_new_protected:Npn \dbf_retokenize:n #1
  {
    \group_begin:
      \cs_set:Npn \obeyedline { ^^J }
      \use:e { \group_end: \tl_retokenize:n {#1} }
  }

% The order is that for screen readers: title, content, picture, source, part of the talk, number.
\msg_new:nnnn { dbftalk } { title-lines }
  { The~title~"#1"~has~#2~lines.~There~is~room~for~#3. }
  { Shorten~it~to~one~sentence~of~up~to~75~characters,~beside~a~picture~to~about~45. }
\msg_new:nnnn { dbftalk } { no-room }
  { A~picture~and~the~room~for~sign~language~do~not~fit~on~one~slide. }
  { Leave~out~one~of~the~two. }
\cs_new_protected:Npn \dbf_content_slide:nn #1#2 % title, body
  {
    \dim_set_eq:NN \l_dbf_text_width_dim \c_dbf_width_dim
    \dim_set:Nn \l_dbf_text_top_dim { \dbf_slide:n { places.body } }
    \int_set:Nn \l_tmpa_int { 2 }
    \bool_if:NT \l_dbf_interpreter_bool
      { \dim_set_eq:NN \l_dbf_text_width_dim \c_dbf_beside_interpreter_dim }
    \bool_if:NT \l_dbf_picture_bool
      {
        \dim_set_eq:NN \l_dbf_text_width_dim \c_dbf_beside_picture_dim
        \dim_set:Nn \l_dbf_text_top_dim { \dbf_slide:n { places.bodyBesidePicture } }
        \int_set:Nn \l_tmpa_int { 3 }
        \bool_if:NT \l_dbf_interpreter_bool { \msg_error:nn { dbftalk } { no-room } }
      }
    \int_set_eq:NN \l_dbf_title_lines_int \l_tmpa_int
    \dbf_new_slide:n
      {
        \tl_gclear:N \g_dbf_picture_tl
        \bool_if:NT \l_dbf_interpreter_bool { \dbf_draw_interpreter: }
        \dbf_content_title:n {#1}
        \dbf_content_body:n {#2}
        \dbf_content_picture:
        \dbf_slide_source:n { \l_dbf_text_width_dim }
        \dbf_check_room:nn { \g_dbf_body_end_dim } { \g_dbf_limit_dim }
        \dbf_slide_part:n { \l_dbf_text_width_dim }
        \dbf_slide_foot:
      }
  }
\int_new:N \l_dbf_title_lines_int
\cs_generate_variant:Nn \msg_warning:nnnnn { nnVee }
\cs_new_protected:Npn \dbf_draw_interpreter:
  {
    \dbf_background:n
      {
        \dbf_area:nnnnn { dbf-blue-800 } { \dbf_slide:n { interpreter.x } } { 0pt }
          { \dbf_slide:n { interpreter.w } } { \dbf_slide:n { captions } }
      }
  }
% If the braces are missing, TeX takes the first letter or command of the text for the title.
\prg_new_conditional:Npnn \dbf_if_stray_token:n #1 { T }
  {
    \tl_if_single_token:nTF {#1}
      {
        \bool_lazy_and:nnTF { \token_if_macro_p:N #1 } { ! \token_if_protected_macro_p:N #1 }
          { \prg_return_false: } { \prg_return_true: }
      }
      { \prg_return_false: }
  }
\cs_new_protected:Npn \dbf_content_title:n #1
  {
    \dbf_if_stray_token:nT {#1} { \msg_error:nne { dbftalk } { no-slide-title } { \theframe } }
    \dbf_register_content:n {#1}
    \dbf_words:nnnnnn { \dbf_text_left: } { \dbf_slide:n { places.title } } { \l_dbf_text_width_dim }
      { title } { title }
      { \dbfheadingfont \color { dbf-heading } \dbf_title:nn { H2 } {#1} }
    \int_compare:nNnT \g_dbf_lines_int > \l_dbf_title_lines_int
      {
        \msg_warning:nnVee { dbftalk } { title-lines } \l_dbf_slide_title_tl
          { \int_use:N \g_dbf_lines_int } { \int_use:N \l_dbf_title_lines_int }
      }
  }

% The body in a box of its own. If it begins with words, their first line stands where the design system
% puts it; a table, a chart, a comparison or a formula begins exactly at the upper edge.
\box_new:N \l_dbf_body_box
\dim_new:N \g_dbf_body_end_dim
\cs_new_protected:Npn \dbf_content_body:n #1
  {
    \dbf_box_set:Nnn \l_dbf_body_box { \l_dbf_text_width_dim }
      {
        \normalsize \color { dbf-text }
        \dim_zero:N \l_dbf_first_height_dim
        #1 \par
        \unskip   % the space below a table or code at the end
      }
    \dim_set:Nn \l_tmpa_dim { \dbf_baseline:nn { body } { body } }
    \dim_set:Nn \l_tmpa_dim
      {
        \l_dbf_text_top_dim
        + \lua_now:e
          { tex.sprint ( dbf.first_shift ( \int_use:N \l_dbf_body_box , \int_eval:n { \l_tmpa_dim } ) .. "sp" ) }
      }
    \dim_gset:Nn \g_dbf_body_end_dim { \l_tmpa_dim + \box_ht_plus_dp:N \l_dbf_body_box }
    \dbf_place:nnn { \dbf_text_left: } { \l_tmpa_dim } { \box_use_drop:N \l_dbf_body_box }
  }
% A block in the body, such as a table or code: a little space below it, and above it if it does not come
% first.
\cs_new_protected:Npn \dbf_put_block:N #1
  {
    \par
    \dim_compare:nNnF \prevdepth < { 0pt } { \vskip 12bp }
    \nointerlineskip
    \box_use_drop:N #1
    \vskip 8bp
  }

% --- A key figure

% \keyfigure{6,2 Millionen}{what it counts}{Quelle: …}: a slide of its own. The number and the sentence
% are its title. What follows the first space of the number is smaller.
\NewDocumentCommand \keyfigure { O { } m m m }
  {
    \group_begin:
      \dbf_slide_keys:n {#1}
      \tl_if_blank:nT {#4} { \msg_error:nnn { dbf } { key-figure-source } {#2} }
      \dbf_new_slide:n
        {
          \dbf_register_content:n { #2 ~ #3 }
          \tag_struct_begin:n { tag = H2 }
          \dbf_words:nnnnnn { \dbf_text_left: } { \dbf_slide:n { places.figure } } { \c_dbf_width_dim }
            { figure } { number }
            {
              \tagpdfparaOff
              \color { dbf-heading }
              \dbf_align_lines:
              \dbf_split_figure:w #2 ~ \q_mark \q_stop
            }
          \dbf_draw_steps:
          \dbf_words:nnnnnn { \dbf_text_left: } { \dbf_slide:n { places.sentence } } { \c_dbf_width_dim }
            { title } { title }
            {
              \dbfheadingfont \color { dbf-heading }
              \dbf_balance:nn { \hsize } {#3}
              \dbf_title_lines:n {#3}
            }
          \tag_struct_end:
          \int_compare:nNnT \g_dbf_lines_int > 2
            { \msg_warning:nnnee { dbftalk } { title-lines } {#3} { \int_use:N \g_dbf_lines_int } { 2 } }
          \dbf_add_source:n {#4}
          \dbf_slide_source:n { \c_dbf_width_dim }
          \dbf_check_room:nn { \g_dbf_end_dim } { \g_dbf_limit_dim }
          \dbf_slide_part:n { \c_dbf_width_dim }
          \dbf_slide_foot:
        }
    \group_end:
  }
\cs_generate_variant:Nn \msg_warning:nnnnn { nnnee }
% If the number is wider than the slide, it becomes smaller.
\msg_new:nnnn { dbftalk } { wide-figure }
  { The~number~"#1"~is~wider~than~the~slide,~so~it~has~become~smaller. }
  { Round~it:~there~is~room~for~five~characters~and~one~word. }
\cs_new_protected:Npn \dbf_split_figure:w #1 ~ #2 \q_stop
  {
    \tl_set:Nn \l_tmpa_tl { \dbf_figure_font: #1 }
    \tl_if_eq:nnF {#2} { \q_mark }
      {
        \dbf_split_figure_word:w #2
        \tl_put_right:Nn \l_tmpa_tl { \  }
        \tl_put_right:NV \l_tmpa_tl \l_tmpb_tl
      }
    \SuspendTagging { \dbf_split_figure:w }
    \hbox_set:Nn \l_tmpa_box { \l_tmpa_tl }
    \ResumeTagging { \dbf_split_figure:w }
    \dim_compare:nNnT { \box_wd:N \l_tmpa_box } > { \hsize }
      {
        \msg_warning:nnn { dbftalk } { wide-figure } {#1}
        \fontsize
          { \fp_eval:n { trunc ( \f@size * \dim_to_fp:n { \hsize } / \dim_to_fp:n { \box_wd:N \l_tmpa_box } ) } }
          { \baselineskip }
        \selectfont
      }
    \noindent \dbf_mc:n { \l_tmpa_tl \dbf_spoken_space: } \par
  }
\cs_new_protected:Npn \dbf_split_figure_word:w #1 ~ \q_mark
  {
    \tl_set:Nn \l_tmpb_tl
      { { \dbfheadingfont \fontsize { \dim_eval:n { \dbf_slide:n { size.large } } } { \baselineskip } \selectfont #1 } }
  }
% Four steps from blue to yellow. The stripe comes in from the edge, so its right end is round.
\cs_new_protected:Npn \dbf_draw_steps:
  {
    \dbf_background:n
      {
        \int_step_inline:nn { 3 }
          {
            \dbf_area:nnnnn { dbf-step-##1 } { \dbf_slide:n { steps.w } * ( ##1 - 1 ) / 4 } { \dbf_slide:n { steps.y } }
              { \dbf_slide:n { steps.w } / 4 + .5bp } { \dbf_slide:n { steps.h } }
          }
        \dbf_draw_stripe:nnnnn { dbf-step-4 } { \dbf_slide:n { steps.w } * 3 / 4 } { \dbf_slide:n { steps.y } }
          { \dbf_slide:n { steps.w } / 4 } { \dbf_slide:n { steps.h } }
      }
  }

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 8  Text, lists and code
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Lists: the sign or the number begins where the title begins. A list inside another one is smaller.
\dim_new:N \l_dbf_list_margin_dim
\skip_new:N \l_dbf_list_skip
\cs_new_protected:Npn \dbf_list_spacing:
  {
    \dim_set_eq:NN \leftmargin \l_dbf_list_margin_dim
    \dbf_widen_label_column:
    \dim_set:Nn \labelwidth { \dim_max:nn { 0pt } { \leftmargin - \labelsep } }
    \skip_zero:N \topsep
    \skip_zero:N \partopsep
    \skip_zero:N \itemsep
    \skip_set_eq:NN \parsep \l_dbf_list_skip
  }
\tl_map_inline:nn { \@listi \@listI \@listii \@listiii \@listiv } { \cs_set_protected:Npn #1 { \dbf_list_spacing: } }
\@beginparpenalty = 0 \scan_stop:
\cs_new_protected:Npn \dbf_list_settings:nnnn #1#2#3#4 % margin, space behind labels, between items, style of labels
  {
    \int_compare:nNnT \@listdepth > 0 { \mode_if_horizontal:T { \par } \small }
    \dim_set:Nn \l_dbf_list_margin_dim {#1}
    \dim_set:Nn \labelsep {#2}
    \skip_set:Nn \l_dbf_list_skip {#3}
    \tl_set:Nn \l_dbf_label_style_tl {#4}
  }
\AddToHook { env/itemize/begin } [ dbftalk ]
  { \dbf_list_settings:nnnn { 24bp } { 6bp } { \dbf_paragraph_skip: } { \normalfont \color { dbf-ornament } } }
\AddToHook { env/enumerate/begin } [ dbftalk ]
  {
    \dbf_list_settings:nnnn { 36bp } { 6bp } { \dbf_paragraph_skip: } { \normalfont \color { dbf-ornament-text } }
    \dbf_labels_begin:
  }
\AddToHook { env/enumerate/end } [ dbftalk ] { \dbf_labels_end: }
% Terms with explanations, in two columns. A term longer than about twelve characters moves the second
% column of the whole list. Beside a picture there is no room for two columns.
\AddToHook { env/description/begin } [ dbftalk ]
  {
    \dbf_list_settings:nnnn { \dbf_slide:n { begin.explanation } - \dbf_text_left: } { \dbf_slide:n { gutter } } { 16bp }
      { \normalfont \bfseries \color { dbf-heading } }
    \dim_compare:nNnTF \linewidth < { 480bp }
      { \dim_zero:N \l_dbf_list_margin_dim \dim_set:Nn \labelsep { .3em } \dim_set_eq:NN \itemindent \labelsep }
      { \dbf_labels_begin: }
  }
\AddToHook { env/description/end } [ dbftalk ]
  { \dim_compare:nNnF \l_dbf_list_margin_dim = { 0pt } { \dbf_labels_end: } }
\cs_new_protected:Npn \dbf_term:n #1 % adds a colon, for screen readers, too
  { \dbf_label:n { #1 \lua_now:n { if~not~dbf.has_final_sign()~then~tex.sprint(-2, ":")~end } } }
\AddToHook { begindocument/end } [ dbftalk/lists ]
  {
    \EditInstance { item } { basic } { label-format = \dbf_label:n {#1} , label-align = left }
    \EditInstance { item } { description } { label-format = \dbf_term:n {#1} , label-align = left }
  }
\cs_set_nopar:Npn \labelitemi { \textbullet }
\cs_set_nopar:Npn \labelitemii { \textendash }
\cs_set_eq:NN \labelitemiii \labelitemi
\cs_set_eq:NN \labelitemiv \labelitemii
\cs_set_nopar:Npn \labelenumi { \theenumi. }
\cs_set_nopar:Npn \labelenumii { \theenumii ) }
\cs_set_nopar:Npn \labelenumiii { \theenumiii. }

% When a colour ends, LaTeX may take away the space before it and set it again. For \marker, this space would
% be marked, too, and screen readers would not notice it. A kern in between protects it.
\NewCommandCopy \dbf_marker:n \marker
\RenewDocumentCommand \marker { m } { \mode_leave_vertical: \kern 0pt \dbf_marker:n {#1} }
% Slides have no other emphasis than Bold.
\RenewDocumentCommand \alert { D <> { all } m } { \textbf {#2} }

% Code on a pale surface, as large as the words in a chart.
\box_new:N \l_dbf_content_box
\AddToHook { env/verbatim/before }
  {
    \par
    \group_begin:
      \small
      \dim_set_eq:NN \l_dbf_line_dim \baselineskip
      \vbox_set:Nw \l_dbf_content_box
        \dbf_box_paragraphs:n { \linewidth - 40bp }
        \dbf_listing_begin:
  }
\AddToHook { env/verbatim/after }
  {
      \par
      \vbox_set_end:
      \dbf_trim_listing:N \l_dbf_content_box
      \hbox_set:Nn \l_dbf_words_box
        {
          \dbf_artifact:n
            {
              \hbox_to_zero:n
                {
                  \color { dbf-surface-code }
                  \vrule width \linewidth height \dim_eval:n { \box_ht:N \l_dbf_content_box + 14bp }
                    depth \dim_eval:n { \box_dp:N \l_dbf_content_box + 14bp }
                  \hss
                }
            }
          \hskip 20bp
          \box_use_drop:N \l_dbf_content_box
        }
      \dbf_put_block:N \l_dbf_words_box
    \group_end:
  }

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 9  Pictures
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% \image[alt={…}, caption={…}, source={…}]{file}: the picture fills the right half of the slide, and the
% words take the left one. With "whole", it stays in one piece on navy, for logos and drawings.
\msg_set:nnnn { dbf } { no-alt }
  { The~picture~"#1"~has~no~alternative~text. }
  {
    Say~in~alt=\c_left_brace_str ...\c_right_brace_str \ what~the~picture~shows,~in~up~to~120~characters.~
    A~picture~that~only~decorates~does~not~belong~on~a~slide.
  }
\msg_new:nnnn { dbftalk } { alt-length }
  { The~alternative~text~"#1"~has~#2~characters. }
  { On~slides,~up~to~120~are~enough:~people~hear~it~while~somebody~speaks. }
\msg_new:nnnn { dbftalk } { picture-place }
  { The~picture~"#1"~cannot~stand~here. }
  { There~is~one~picture~on~a~slide,~directly~in~the~frame~and~not~in~a~list~or~column. }
\tl_new:N \l_dbf_alt_tl
\tl_new:N \l_dbf_caption_tl
\tl_new:N \l_dbf_source_tl
\bool_new:N \l_dbf_whole_bool
\tl_new:N \g_dbf_picture_tl       % the file; nothing if the slide has no picture
\tl_new:N \g_dbf_picture_alt_tl
\bool_new:N \g_dbf_picture_whole_bool
\keys_define:nn { dbftalk / image }
  {
    alt .tl_set:N = \l_dbf_alt_tl ,
    caption .tl_set:N = \l_dbf_caption_tl ,
    source .tl_set:N = \l_dbf_source_tl ,
    whole .bool_set:N = \l_dbf_whole_bool ,
  }
\cs_new_protected:Npn \dbf_check_alt:N #1
  {
    \dbf_plain_text:n {#1}
    \int_compare:nNnT { \str_count:N \l_dbf_plain_tl } > { 120 }
      { \msg_warning:nnVe { dbftalk } { alt-length } \l_dbf_plain_tl { \str_count:N \l_dbf_plain_tl } }
  }
\NewDocumentCommand \image { O { } m }
  {
    \group_begin:
      \keys_set:nn { dbftalk / image } {#1}
      \tl_if_blank:VT \l_dbf_alt_tl { \msg_error:nnn { dbf } { no-alt } {#2} }
      \dbf_check_alt:N \l_dbf_alt_tl
      \bool_lazy_and:nnTF { \l_dbf_picture_bool } { \tl_if_empty_p:N \g_dbf_picture_tl }
        {
          \tl_gset:Nn \g_dbf_picture_tl {#2}
          \tl_gset_eq:NN \g_dbf_picture_alt_tl \l_dbf_alt_tl
          \bool_gset_eq:NN \g_dbf_picture_whole_bool \l_dbf_whole_bool
          \dbf_add_source:V \l_dbf_caption_tl
          \dbf_add_source:V \l_dbf_source_tl
        }
        { \msg_error:nnn { dbftalk } { picture-place } {#2} }
    \group_end:
    \ignorespaces
  }
\tl_set:Ne \l_dbf_picture_edges_tl
  {
    0pt ~ \dim_use:N \l_dbf_overrun_dim \c_space_tl
    -\dim_use:N \l_dbf_overrun_dim \c_space_tl -\dim_use:N \l_dbf_overrun_dim
  }
\cs_new_protected:Npn \dbf_content_picture:
  {
    \tl_if_empty:NF \g_dbf_picture_tl
      { \bool_if:NTF \g_dbf_picture_whole_bool { \dbf_picture_whole: } { \dbf_picture_cover: } }
  }
\cs_new_protected:Npn \dbf_picture_cover:
  {
    \dbf_place:nnn { .5\l_dbf_page_width_dim } { -\l_dbf_overrun_dim }
      {
        \hbox:n
          {
            \dbf_cover_picture:nnVV
              { .5\l_dbf_page_width_dim + \l_dbf_overrun_dim } { \l_dbf_page_height_dim + 2\l_dbf_overrun_dim }
              \g_dbf_picture_alt_tl \g_dbf_picture_tl
          }
      }
  }
% The margin around it is that of the slide, and it ends where captions may lie.
\cs_new_protected:Npn \dbf_picture_whole:
  {
    \dbf_background:n
      {
        \dbf_area:nnnnn { dbf-surface-emphasis } { .5\l_dbf_page_width_dim } { 0pt }
          { .5\l_dbf_page_width_dim } { \l_dbf_page_height_dim }
      }
    \dbf_place:nnn { .5\l_dbf_page_width_dim + \dbf_text_left: } { \dbf_text_left: }
      {
        \vbox_to_ht:nn { \dbf_slide:n { captions } - \dbf_text_left: }
          {
            \vss
            \hbox_to_wd:nn { .5\l_dbf_page_width_dim - \dbf_text_left: * 2 }
              {
                \hss
                \use:e
                  {
                    \exp_not:N \includegraphics
                      [
                        alt = { \exp_not:V \g_dbf_picture_alt_tl } , keepaspectratio ,
                        width = \dim_eval:n { .5\l_dbf_page_width_dim - \dbf_text_left: * 2 } ,
                        height = \dim_eval:n { \dbf_slide:n { captions } - \dbf_text_left: }
                      ]
                      { \exp_not:V \g_dbf_picture_tl }
                  }
                \hss
              }
            \vss
          }
      }
  }

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 10  Comparisons
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% \begin{comparison} \side{Unklar}{…} \side{Klar}{…} \end{comparison}: two halves that are built in the same
% way, with a heading for each, because people who listen do not learn what stands left and right.
\msg_new:nnnn { dbftalk } { sides }
  { A~comparison~has~two~sides,~not~#1. }
  { Compare~more~than~two~things~in~a~table~or~a~chart. }
\seq_new:N \l_dbf_sides_seq
\box_new:N \l_dbf_side_a_box
\box_new:N \l_dbf_side_b_box
\dim_new:N \l_dbf_side_width_dim
\dim_new:N \l_dbf_side_name_dim   % how high the headings are
\NewDocumentCommand \side { m +m } { \seq_put_right:Nn \l_dbf_sides_seq { {#1} {#2} } \ignorespaces }
\NewDocumentEnvironment { comparison } { }
  { \par \seq_clear:N \l_dbf_sides_seq \ignorespaces }
  {
    \par
    \int_compare:nNnTF { \seq_count:N \l_dbf_sides_seq } = 2
      {
        \dim_set:Nn \l_dbf_side_width_dim { ( \linewidth - \dbf_slide:n { sides.gap } ) / 2 }
        \dbf_side_size:
        \dim_zero:N \l_dbf_side_name_dim
        \seq_map_inline:Nn \l_dbf_sides_seq { \dbf_side_measure:nn ##1 }
        \exp_last_unbraced:Ne \dbf_side:nnN { \seq_item:Nn \l_dbf_sides_seq { 1 } } \l_dbf_side_a_box
        \exp_last_unbraced:Ne \dbf_side:nnN { \seq_item:Nn \l_dbf_sides_seq { 2 } } \l_dbf_side_b_box
        \hbox_set:Nn \l_dbf_words_box
          { \box_use_drop:N \l_dbf_side_a_box \hskip \dbf_slide:n { sides.gap } \box_use_drop:N \l_dbf_side_b_box }
        \dbf_put_block:N \l_dbf_words_box
      }
      { \msg_error:nne { dbftalk } { sides } { \seq_count:N \l_dbf_sides_seq } }
  }
% One size for both halves: the larger one, if both need at most three lines in it.
\tl_new:N \l_dbf_side_size_tl
\cs_new_protected:Npn \dbf_side_size:
  {
    \tl_set:Nn \l_dbf_side_size_tl { large }
    \seq_map_inline:Nn \l_dbf_sides_seq
      {
        \group_begin:
          \dim_set_eq:NN \hsize \l_dbf_side_width_dim
          \SuspendTagging { \dbf_side_size: }
          \bool_set_false:N \l_dbf_ties_bool
          \int_set:Nn \l_dbf_heading_hyphen_int { 10000 }
          \exp_args:Nnno \dbf_large_type_try:nnnn { large } { 3 } { example } { \use_ii:nn ##1 }
          \ResumeTagging { \dbf_side_size: }
        \group_end:
        \bool_if:NF \g_dbf_fits_bool { \tl_set:Nn \l_dbf_side_size_tl { title } }
      }
  }
\cs_new_protected:Npn \dbf_side_measure:nn #1#2
  {
    \SuspendTagging { \dbf_side_measure:nn }
    \dbf_box_set:Nnn \l_tmpa_box { \l_dbf_side_width_dim } { \dbf_side_name:n {#1} }
    \ResumeTagging { \dbf_side_measure:nn }
    \dim_set:Nn \l_dbf_side_name_dim
      { \dim_max:nn { \l_dbf_side_name_dim } { \dbf_leading:nn { body } { source } * \g_dbf_lines_int } }
  }
\cs_new_protected:Npn \dbf_side_name:n #1
  {
    \skip_zero:N \parskip
    \dbf_type:nn { body } { source }
    \bfseries \color { dbf-heading }
    \dbf_tagged:nn { tag = H3 } {#1}
    \int_gset:Nn \g_dbf_lines_int { \prevgraf }
  }
\cs_new_protected:Npn \dbf_side:nnN #1#2#3 % heading, words, box
  {
    \vbox_set_top:Nn #3
      {
        \dbf_box_paragraphs:n { \l_dbf_side_width_dim }
        \dbf_artifact:n { \color { dbf-border-control } \hrule height 2bp depth 0pt }
        \nointerlineskip
        \vbox_to_zero:n
          {
            \kern \dim_eval:n { \dbf_slide:n { sides.name } - 2bp }
            \vbox_top:n { \kern 0pt \dbf_side_name:n {#1} }
            \vss
          }
        \nointerlineskip
        % The design system gives the place of the example below a heading of one line.
        \kern \dim_eval:n
          { \dbf_slide:n { sides.example } - 2bp - \dbf_leading:nn { body } { source } + \l_dbf_side_name_dim }
        \vbox_top:n
          {
            \kern 0pt
            \skip_zero:N \parskip
            \dbf_type:nn { \l_dbf_side_size_tl } { example }
            \color { dbf-text }
            \noindent #2 \par
          }
      }
  }
% The look of a link as an example that leads nowhere.
\NewDocumentCommand \samplelink { m } { { \color { dbf-link } \dbf_line_artifact:n { \dbf_link_line: } #1 } }

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 11  Tables and charts
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% \begin{datatable}[source={…}, header-rows=1, header-columns=1]{lr} … \end{datatable}: as with dbfdoc, but
% without a caption, because the title of the slide says what the table shows. Rows are 33 points high.
\keys_define:nn { dbftalk / table }
  {
    source .tl_set:N = \l_dbf_source_tl ,
    header-rows .int_set:N = \l_dbf_header_rows_int ,
    header-columns .int_set:N = \l_dbf_header_columns_int ,
  }
\msg_new:nnnn { dbftalk } { table-header }
  { This~table~has~no~header~cells. }
  { Without~header~cells,~screen~readers~cannot~say~what~a~cell~means.~Set~header-rows~or~header-columns. }
\NewDocumentEnvironment { datatable } { O { } m +b } { \dbf_table:nnn {#1} {#2} {#3} } { }
\cs_new_protected:Npn \dbf_table:nnn #1#2#3 % options, columns, body
  {
    \par
    \group_begin:
      \tl_clear:N \l_dbf_source_tl
      \int_set:Nn \l_dbf_header_rows_int { 1 }
      \int_set:Nn \l_dbf_header_columns_int { 1 }
      \keys_set:nn { dbftalk / table } {#1}
      \int_compare:nNnT { \l_dbf_header_rows_int + \l_dbf_header_columns_int } < { 1 }
        { \msg_error:nn { dbftalk } { table-header } }
      \dbf_add_source:V \l_dbf_source_tl
      \tl_set:Nn \l_dbf_columns_tl { @{} #2 @{} }
      \tl_replace_all:Nnn \l_dbf_columns_tl { r } { > { \dbf_equal_figures: } r }
      \dbf_table_rows:n {#3}
      \dbf_table_body:
      \dbf_type:nn { label } { label }
      \dim_zero:N \l_dbf_first_height_dim
      \dim_set:Nn \tabcolsep { 12bp }
      \dim_zero:N \extrarowheight
      \cs_set_nopar:Npn \arraystretch { 1 }
      % Between two lines there are 33 points: one for the line above, 32 for the words.
      \dim_set:Nn \l_tmpa_dim { \dbf_baseline:nn { label } { label } + 1bp }
      \hbox_set:Nn \strutbox
        { \vrule width 0pt height \l_tmpa_dim depth \dim_eval:n { \dbf_slide:n { table.row } - 1bp - \l_tmpa_dim } }
      \dbf_table_headers:
      \dbf_table_width:
      \tagpdfparaOff
      \hbox_set:Nn \l_dbf_words_box
        {
          \use:e
            {
              \exp_not:N \begin { \l_dbf_table_kind_tl } { \dim_use:N \l_tmpa_dim } { \exp_not:V \l_dbf_columns_tl }
                \exp_not:V \l_dbf_body_tl
              \exp_not:N \end { \l_dbf_table_kind_tl }
            }
        }
      \tagpdfparaOn
      \dbf_put_block:N \l_dbf_words_box
    \group_end:
  }
\cs_new_protected:Npn \dbf_table_body:
  {
    \tl_clear:N \l_dbf_body_tl
    \cs_set_protected:Npn \dbf_strong:n ##1 { \bfseries \color { dbf-heading } ##1 }
    \seq_map_inline:Nn \l_dbf_rows_seq
      {
        \int_incr:N \l_dbf_row_int
        \tl_if_head_eq_meaning:nNTF {##1} \total
          { \exp_args:No \dbf_table_strong_cells:n { \use_none:n ##1 } }
          {
            \int_compare:nNnTF \l_dbf_row_int > \l_dbf_header_rows_int
              { \tl_set:Nn \l_dbf_row_tl {##1} } { \dbf_table_strong_cells:n {##1} }
          }
        \tl_put_right:NV \l_dbf_body_tl \l_dbf_row_tl
        \tl_put_right:Ne \l_dbf_body_tl
          {
            \exp_not:n { \\ \dbf_table_line:n }
              { \int_compare:nNnTF \l_dbf_row_int = \l_dbf_header_rows_int { 2bp } { .75bp } }
          }
      }
  }
\cs_new:Npn \dbf_table_line:n #1 { \noalign { \dbf_table_line_draw:n {#1} } }
\cs_new_protected:Npn \dbf_table_line_draw:n #1 % thickness
  {
    \tag_mc_begin:n { artifact }
    { \color { dbf-border-control } \hrule height #1 depth 0pt }
    \tag_mc_end:
    \kern \dim_eval:n { 1bp - #1 }
  }
% A table with a column X is as wide as the text. Another one is as wide as eight of the twelve columns, or
% wider if it has to be.
\tl_new:N \l_dbf_table_kind_tl   % the environment for it
\cs_new_protected:Npn \dbf_table_width: % sets \l_tmpa_dim and completes the columns
  {
    \tl_if_in:NnTF \l_dbf_columns_tl { X }
      {
        \tl_set:Nn \l_dbf_table_kind_tl { tabularx }
        \dim_set_eq:NN \l_tmpa_dim \linewidth
      }
      {
        \tl_set:Nn \l_dbf_table_kind_tl { tabular* }
        \SuspendTagging { \dbf_table_width: }
        \hbox_set:Nn \l_tmpa_box
          {
            \use:e
              {
                \exp_not:n { \begin { tabular } } { \exp_not:V \l_dbf_columns_tl }
                  \exp_not:V \l_dbf_body_tl
                \exp_not:n { \end { tabular } }
              }
          }
        \ResumeTagging { \dbf_table_width: }
        \dim_set:Nn \l_tmpa_dim
          { \dim_min:nn { \linewidth } { \dim_max:nn { \box_wd:N \l_tmpa_box } { \dbf_slide:n { table.w } } } }
        \tl_put_left:Nn \l_dbf_columns_tl { @{} @{ \extracolsep { \fill } } }
      }
  }
\cs_new_protected:Npn \dbf_cell_paragraphs: { \UseInstance { para } { dbf } { } \arraybackslash }
\cs_set:Npn \tabularxcolumn #1 { > { \dbf_cell_paragraphs: } p {#1} }

% \begin{barchart}[alt={…}, source={…}, measured={…}, max=100, values-title={…}, values=false]
%     {Column of the names}{Column of the values}
%   \chartbar*{Zu wenig Kontrast}{83,9\,\%} \chartbar{Leerer Link}{46,3\,\%}
% \end{barchart}
%
% On a slide, a chart is a picture with an alternative text that says what it shows. All values stand in a
% table on a slide of its own, which the class writes after the last one: for those who read the slides
% on their own device. The star marks the bar that the title speaks of. All bars start at zero; the longest
% one takes all the room, unless "max" says how much the full width stands for.
\msg_new:nnnn { dbftalk } { chart-alt }
  { The~chart~has~no~alternative~text. }
  { Say~in~alt=\c_left_brace_str ...\c_right_brace_str \ what~it~shows,~in~up~to~100~characters,~just~like~the~title. }
\msg_new:nnnn { dbftalk } { chart-room }
  { There~is~no~room~for~a~chart~here. }
  { A~chart~needs~a~slide~without~a~picture,~and~it~stands~neither~in~a~list~nor~in~a~column. }
\msg_new:nnnn { dbftalk } { chart-bars }
  { The~chart~has~#1~bars.~There~is~room~for~six. }
  { Put~small~values~together,~or~show~some~of~them~on~another~slide. }
\msg_new:nnnn { dbftalk } { chart-names }
  { The~name~"#1"~is~too~long~for~the~chart. }
  { There~is~room~for~about~24~characters. }
\seq_new:N \l_dbf_bars_seq       % star, colour, name, value
\seq_new:N \g_dbf_values_seq     % the charts whose values come at the end
\fp_new:N \l_dbf_chart_max_fp
\fp_new:N \l_dbf_chart_unit_fp   % how many points one unit is long
\tl_new:N \l_dbf_measured_tl
\tl_new:N \l_dbf_values_title_tl
\bool_new:N \l_dbf_values_bool
\keys_define:nn { dbftalk / chart }
  {
    alt .tl_set:N = \l_dbf_alt_tl ,
    source .tl_set:N = \l_dbf_source_tl ,
    measured .tl_set:N = \l_dbf_measured_tl ,
    max .fp_set:N = \l_dbf_chart_max_fp ,
    values-title .tl_set:N = \l_dbf_values_title_tl ,
    values .bool_set:N = \l_dbf_values_bool ,
  }
\NewDocumentCommand \chartbar { s O { dbf-bar } m m }
  {
    \dbf_chart_number:n {#4}
    \exp_args:NnV \regex_match:nnTF { \A [0-9] } \l_dbf_chart_number_tl
      { \seq_put_right:Nn \l_dbf_bars_seq { {#1} {#2} {#3} {#4} } }
      { \msg_error:nnn { dbf } { chart-value } {#4} }
    \ignorespaces
  }
\NewDocumentEnvironment { barchart } { O { } m m }
  {
    \par
    \fp_zero:N \l_dbf_chart_max_fp
    \bool_set_true:N \l_dbf_values_bool
    \tl_set:Nn \l_dbf_measured_tl {#3}
    \keys_set:nn { dbftalk / chart } {#1}
    \seq_clear:N \l_dbf_bars_seq
    \ignorespaces
  }
  {
    \par
    \tl_if_blank:VT \l_dbf_alt_tl { \msg_error:nn { dbftalk } { chart-alt } }
    \int_compare:nNnT { \seq_count:N \l_dbf_bars_seq } > 6
      { \msg_warning:nne { dbftalk } { chart-bars } { \seq_count:N \l_dbf_bars_seq } }
    \dbf_chart_source:
    \bool_if:NT \l_dbf_values_bool
      {
        \tl_put_right:Ne \l_dbf_alt_tl
          { ~ \exp_not:N \dbftalkallvaluesname \c_space_tl \property_ref:nn { dbf/values/\theframe } { dbf/slide } . }
        \dbf_chart_keep:nn {#2} {#3}
      }
    \dbf_check_alt:N \l_dbf_alt_tl
    \dim_compare:nNnTF \linewidth < { 480bp }
      { \msg_error:nn { dbftalk } { chart-room } }
      { \dbf_chart_unit: \dbf_chart_draw: }
  }
% "Anteil der Startseiten. Quelle: …"
\cs_new_protected:Npn \dbf_chart_source:
  {
    \tl_if_blank:VTF \l_dbf_measured_tl
      { \dbf_add_source:V \l_dbf_source_tl }
      {
        \tl_if_blank:VTF \l_dbf_source_tl
          { \dbf_add_source:V \l_dbf_measured_tl }
          {
            \exp_args:Ne \dbf_add_source:n { \exp_not:V \l_dbf_measured_tl . ~ \exp_not:V \l_dbf_source_tl }
          }
      }
  }
\cs_new_protected:Npn \dbf_chart_draw:
  {
    \SuspendTagging { \dbf_chart_draw: }
    \vbox_set:Nn \l_dbf_content_box
      {
        \dbf_box_paragraphs:n { \linewidth }
        \skip_zero:N \parskip
        \seq_map_inline:Nn \l_dbf_bars_seq { \dbf_chart_row:nnnn ##1 }
      }
    \ResumeTagging { \dbf_chart_draw: }
    \box_set_ht:Nn \l_dbf_content_box { \box_ht_plus_dp:N \l_dbf_content_box }
    \hbox_set:Nn \l_dbf_words_box
      {
        \use:e
          {
            \exp_not:n { \begin { picture } } [ alt = { \exp_not:V \l_dbf_alt_tl } ]
              ( \dim_use:N \linewidth , \dim_eval:n { \box_ht:N \l_dbf_content_box } )
          }
          \put ( 0pt , 0pt ) { \box_use_drop:N \l_dbf_content_box }
        \end { picture }
      }
    \dbf_put_block:N \l_dbf_words_box
  }
\dim_const:Nn \c_dbf_bar_left_dim { \dbf_slide:n { chart.bars } }   % where the bars begin, from the left margin
\dim_const:Nn \c_dbf_bar_name_dim { \c_dbf_bar_left_dim - 12bp }     % room for the names beside them
\cs_new_protected:Npn \dbf_chart_font: { \dbf_type:nn { label } { label } }
\cs_new_protected:Npn \dbf_chart_value:nn #1#2 % star, value
  { \IfBooleanTF {#1} { { \bfseries \color { dbf-heading } #2 } } { #2 } }
\cs_new_protected:Npn \dbf_chart_unit:
  {
    \fp_set:Nn \l_dbf_chart_unit_fp { inf }
    \SuspendTagging { \dbf_chart_unit: }
    \seq_map_inline:Nn \l_dbf_bars_seq { \dbf_chart_unit:nnnn ##1 }
    \ResumeTagging { \dbf_chart_unit: }
    \fp_compare:nNnT \l_dbf_chart_max_fp > { 0 }
      {
        \fp_set:Nn \l_dbf_chart_unit_fp
          {
            % As long as in the design system, where the bar for 100 % leaves room for its value.
            min ( \l_dbf_chart_unit_fp ,
              ( \linewidth - \c_dbf_bar_left_dim ) / ( \c_dbf_width_dim - \c_dbf_bar_left_dim )
              * 100 * \dim_to_decimal_in_bp:n { \dbf_slide:n { chart.percent } } / \l_dbf_chart_max_fp )
          }
      }
  }
\cs_new_protected:Npn \dbf_chart_unit:nnnn #1#2#3#4
  {
    \dbf_chart_number:n {#4}
    \hbox_set:Nn \l_tmpa_box { \dbf_chart_font: \dbf_chart_value:nn {#1} {#4} }
    \fp_compare:nNnT \l_dbf_chart_number_tl > { 0 }
      {
        \fp_set:Nn \l_dbf_chart_unit_fp
          {
            min ( \l_dbf_chart_unit_fp ,
              \dim_to_decimal_in_bp:n { \linewidth - \c_dbf_bar_left_dim - 10bp - \box_wd:N \l_tmpa_box }
              / \l_dbf_chart_number_tl )
          }
      }
  }
\cs_new_protected:Npn \dbf_chart_row:nnnn #1#2#3#4 % star, colour, name, value
  {
    \dbf_chart_number:n {#4}
    \hbox_set:Nn \l_tmpa_box { \dbf_chart_font: #3 }
    \dim_compare:nNnT { \box_wd:N \l_tmpa_box } > { \c_dbf_bar_name_dim }
      { \msg_warning:nnn { dbftalk } { chart-names } {#3} }
    \nointerlineskip
    \hbox:n
      {
        \vrule width 0pt height \dbf_baseline:nn { label } { label }
          depth \dim_eval:n { \dbf_slide:n { chart.row } - \dbf_baseline:nn { label } { label } }
        \hbox_to_wd:nn { \c_dbf_bar_name_dim } { \hss \box_use_drop:N \l_tmpa_box }
        \hskip \dim_eval:n { \c_dbf_bar_left_dim - \c_dbf_bar_name_dim }
        {
          \color { \IfBooleanTF {#1} { dbf-heading } {#2} }
          \dim_set:Nn \l_tmpa_dim { \dbf_baseline:nn { label } { label } - 2bp }
          \vrule width \fp_eval:n { round ( \l_dbf_chart_unit_fp * \l_dbf_chart_number_tl , 3 ) } bp
            height \l_tmpa_dim depth \dim_eval:n { \dbf_slide:n { chart.bar } - \l_tmpa_dim }
        }
        \hskip 10bp
        \dbf_chart_font: \dbf_chart_value:nn {#1} {#4}
      }
  }

% Keeps the values for the end of the talk: the number of the slide, the title, the columns, the rows and
% the source.
\cs_new_protected:Npn \dbf_chart_keep:nn #1#2 % columns of the names and of the values
  {
    \tl_set:Nn \l_tmpa_tl { #1 & #2 \\ }
    \seq_map_inline:Nn \l_dbf_bars_seq { \dbf_chart_keep_row:nnnn ##1 }
    \seq_gput_right:Ne \g_dbf_values_seq
      {
        { \theframe } { \exp_not:V \l_dbf_values_title_tl }
        { \exp_not:V \l_tmpa_tl } { \exp_not:V \l_dbf_source_tl }
      }
  }
\cs_new_protected:Npn \dbf_chart_keep_row:nnnn #1#2#3#4 { \tl_put_right:Nn \l_tmpa_tl { #3 & #4 \\ } }
\property_new:nnnn { dbf/slide } { now } { ?? } { \int_use:N \c@frame }
\AddToHook { enddocument } [ dbftalk ]
  { \seq_map_inline:Nn \g_dbf_values_seq { \dbf_values_slide:nnnn #1 } }
\cs_new_protected:Npn \dbf_values_slide:nnnn #1#2#3#4 % number of the slide with the chart, title, rows, source
  {
    \group_begin:
      \bool_set_false:N \l_dbf_picture_bool
      \dbf_slide_keys:n { }
      \tl_set:Nn \l_dbf_part_tl { \dbftalkvaluesname {} ~ #1 }
      \tl_if_blank:nTF {#2}
        { \tl_set_eq:NN \l_tmpa_tl \l_dbf_part_tl \tl_clear:N \l_dbf_part_tl }
        { \tl_set:Nn \l_tmpa_tl {#2} }
      \exp_args:NV \dbf_content_slide:nn \l_tmpa_tl
        {
          \property_record:nn { dbf/values/#1 } { dbf/slide }
          \dbf_table:nnn { source = {#4} } { l r } {#3}
        }
    \group_end:
  }

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 12  Title, parts and other slides on navy
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% --- What the talk says about itself, beside the shared data

\tl_new:N \g_dbf_doc_occasion_tl
\tl_new:N \g_dbf_doc_slides_tl
\tl_new:N \g_dbf_doc_website_tl
\tl_new:N \g_dbf_doc_email_tl
\tl_gset:Nn \g_dbf_doc_slides_tl { \q_no_value }
\tl_gset:Nn \g_dbf_doc_website_tl { https://digitale-barrierefreiheit.org }
\tl_gset:Nn \g_dbf_doc_email_tl { verein@digitale-barrierefreiheit.org }
\keys_define:nn { dbf / info }
  {
    occasion .tl_gset:N = \g_dbf_doc_occasion_tl ,
    slides .tl_gset:N = \g_dbf_doc_slides_tl ,
    website .tl_gset:N = \g_dbf_doc_website_tl ,
    email .tl_gset:N = \g_dbf_doc_email_tl ,
  }
\msg_new:nnnn { dbftalk } { no-address }
  { The~talk~does~not~say~where~its~slides~are. }
  {
    With~the~address,~people~can~follow~the~slides~on~their~own~device~from~the~start:~
    \token_to_str:N \documentinfo \c_left_brace_str slides=https://...\c_right_brace_str .~If~there~is~
    none,~leave~it~empty:~slides=\c_left_brace_str \c_right_brace_str
  }
\AtBeginDocument
  {
    \tl_if_eq:NnT \g_dbf_doc_slides_tl { \q_no_value }
      { \msg_warning:nn { dbftalk } { no-address } \tl_gclear:N \g_dbf_doc_slides_tl }
  }
% "Folien: example.org/talk", and other addresses in the short form that people type.
\cs_new_protected:Npn \dbf_slides_address:
  {
    \tl_if_empty:NF \g_dbf_doc_slides_tl
      {
        \dbf_tagged:nn { tag = P }
          { { \color { dbf-text-muted } \dbftalkslidesname : } ~ \dbf_short_link:nN { } \g_dbf_doc_slides_tl }
      }
  }
\cs_new_protected:Npn \dbf_short_link:nN #1#2 % what comes before the address in the link, address
  {
    \str_set:NV \l_dbf_address_str #2
    \dbf_short_address:N \l_dbf_address_str
    \use:e
      { \exp_not:N \href { #1 \exp_not:V #2 } { \exp_not:N \dbf_address:n { \str_use:N \l_dbf_address_str } } }
  }

% --- The title slide

\RenewDocumentCommand \maketitle { O { } }
  {
    \group_begin:
      \dbf_slide_keys:n {#1}
      \dbf_new_stage:n
        {
          \dbf_register_opening:V \g_dbf_doc_title_tl
          \use:c { dbf_opening_ \l_dbf_look_tl : }
        }
    \group_end:
  }
% The ring: the title stands in the opening of a large one. Who speaks, the occasion and the address of the
% slides stand beside it, and above them the name of the association. The logo would be a second ring. A long
% subtitle would run over the yellow segment, so its further lines stay inside the ring, four columns wide.
\cs_new_protected:Npn \dbf_opening_ring:
  {
    \dbf_background:n { \dbf_draw_ring:nn { title } { \dbf_slide:n { rings.title.fills } } }
    \dbf_opening_title:nnnnn { places } { \dbf_slide:n { begin.title } }
      { \dbf_slide:n { right } - \dbf_slide:n { begin.title } }
      { \dbf_slide:n { right } - \dbf_slide:n { begin.title } }
      { ( \dbf_slide:n { column } + \dbf_slide:n { gutter } ) * 4 - \dbf_slide:n { gutter } * 2 }
    \dim_gset:Nn \g_dbf_end_dim   % what stands beside them is below the first line of a subtitle that reaches so far
      {
        \dim_compare:nNnTF { \l_dbf_subtitle_dim + \dbf_slide:n { gutter } }
          < { \dbf_slide:n { begin.beside } - \dbf_slide:n { begin.title } }
          { \dbf_slide:n { places.talkEnd } }
          { \dbf_slide:n { places.subtitle } + \dbf_leading:nn { body } { single } }
      }
    \dbf_opening_person:nnn { places } { \dbf_slide:n { begin.beside } }
      { \dbf_slide:n { right } - \dbf_slide:n { begin.beside } }
    \dbf_words:nnnnnn { \dbf_slide:n { begin.beside } } { \dbf_slide:n { places.association } }
      { \dbf_slide:n { right } - \dbf_slide:n { begin.beside } } { label } { label }
      { \bfseries \dbf_tagged:nn { tag = P } { \c_dbf_association_tl } }
  }
% Line by line: all words begin at the margin, and the title ends before the dots. The stripes run out of
% the slide. The logo names the association, for screen readers with its alternative text.
\cs_new_protected:Npn \dbf_opening_lines:
  {
    \dbf_keep_marks_inside:   % a mark of the title would almost touch the edge of the slide
    \dbf_background:n { \dbf_draw_dots_and_stripes: }
    \dbf_opening_title:nnnnn { lines.places } { \dbf_text_left: }
      { \dbf_slide:n { lines.widths.title } } { \dbf_slide:n { lines.widths.subtitle } }
      { \dbf_slide:n { lines.widths.subtitle } }
    \dbf_opening_person:nnn { lines.places } { \dbf_text_left: } { \dbf_slide:n { lines.widths.person } }
    \dbf_place:nnn { \dbf_slide:n { lines.logo.x } } { \dbf_slide:n { lines.logo.y } }
      {
        \hbox:n
          {
            \includegraphics [ alt = { \dbflogoname } , width = \dbf_slide:n { lines.logo.w } ]
              { \c_dbf_folder_tl assets/logo/logo-wordmark-dark }
          }
      }
  }
% The title grows upwards from its lower edge, the subtitle downwards.
\dim_new:N \l_dbf_subtitle_dim   % how wide the subtitle would be in one line
\cs_new_protected:Npn \dbf_opening_title:nnnnn #1#2#3#4#5
    % places of this look, x, widths of the title, of the first line of the subtitle and of its other lines
  {
    \dbf_words_above:nnnnnnV {#2} {#3} { \dbf_slide:n { #1.talkEnd } }
      { { huge } { 2 } , { large } { 3 } } { talk } { H1 } \g_dbf_doc_title_tl
    \dim_zero:N \l_dbf_subtitle_dim
    \tl_if_empty:NF \g_dbf_doc_subtitle_tl
      {
        \SuspendTagging { \dbf_opening_title:nnnnn }
        \hbox_set:Nn \l_tmpa_box { \dbf_type:nn { body } { single } \g_dbf_doc_subtitle_tl }
        \ResumeTagging { \dbf_opening_title:nnnnn }
        \dim_set:Nn \l_dbf_subtitle_dim { \box_wd:N \l_tmpa_box }
        \dbf_words:nnnnnn {#2} { \dbf_slide:n { #1.subtitle } } {#4} { body } { single }
          {
            \color { dbf-text-muted }
            \parshape = 2 ~ 0pt \dim_eval:n {#4} ~ 0pt \dim_eval:n {#5} \scan_stop:
            \dbf_tagged:nn { tag = P } { \g_dbf_doc_subtitle_tl }
          }
        \dbf_check_room:nn { \g_dbf_end_dim } { \dbf_slide:n { captions } }
      }
  }
\cs_new_protected:Npn \dbf_opening_person:nnn #1#2#3 % places of this look, x, width
  {
    \dbf_words_set:Nnnnn \l_dbf_words_box {#3} { label } { label }
      {
        \color { dbf-text }
        \tl_if_eq:NNF \g_dbf_doc_author_tl \c_dbf_association_tl
          { { \bfseries \dbf_tagged:nn { tag = P } { \g_dbf_doc_author_tl } } }
        \bool_lazy_and:nnF { \tl_if_empty_p:N \g_dbf_doc_occasion_tl } { \tl_if_empty_p:N \g_dbf_doc_date_tl }
          {
            \group_begin:
              \color { dbf-text-muted }
              \dbf_tagged:nn { tag = P }
                {
                  \g_dbf_doc_occasion_tl
                  \bool_lazy_or:nnF { \tl_if_empty_p:N \g_dbf_doc_occasion_tl } { \tl_if_empty_p:N \g_dbf_doc_date_tl }
                    { , ~ }
                  \g_dbf_doc_date_tl
                }
            \group_end:
          }
        \dbf_slides_address:
      }
    \dbf_place_below:Nnnn \l_dbf_words_box {#2} { \dbf_slide:n { #1.person } } { \dbf_slide:n { captions } }
    \dbf_check_room:nn { \g_dbf_end_dim } { \dbf_slide:n { captions } }
  }

% --- A new part

% \section[short name]{Wo Barrieren stehen}: a slide of its own shows how far the talk is. The short name
% stands above the titles of the slides that follow.
\msg_new:nnnn { dbftalk } { starred-part }
  { Every~part~of~a~talk~has~a~number,~so~\token_to_str:N \section * ~does~not~exist. }
  { Leave~out~the~star,~or~write~a~frame~without~a~part. }
\msg_new:nnnn { dbftalk } { one-part }
  { The~talk~has~only~one~part. }
  { Divide~it~into~at~least~two~parts,~or~leave~out~\token_to_str:N \section . }
\msg_new:nnnn { dbftalk } { no-level }
  { A~talk~has~parts~and~slides,~but~no~#1. }
  { The~title~of~a~slide~says~what~it~is~about.~Give~it~a~frame~instead. }
\property_new:nnnn { dbf/parts } { now } { 0 } { \int_use:N \c@section }
\tl_new:N \l_dbf_name_tl
\tl_new:N \l_dbf_short_name_tl
\property_new:nnnn { dbf/name } { now } { } { \exp_not:V \l_dbf_name_tl }
\property_new:nnnn { dbf/short-name } { now } { } { \exp_not:V \l_dbf_short_name_tl }
\AddToHook { enddocument/afterlastpage } [ dbftalk ]
  {
    \property_record:nn { dbf/talk } { dbf/parts }
    \int_compare:nNnT \c@section = 1 { \msg_warning:nn { dbftalk } { one-part } }
  }
\AssignTaggingSocketPlug { talk/sec/title } { noop }   % a heading that nobody sees; ours is on the slide
\NewCommandCopy \dbf_talk_section:w \section
\RenewDocumentCommand \section { s O {#3} m }
  {
    \IfBooleanT {#1} { \msg_error:nn { dbftalk } { starred-part } }
    \dbf_talk_section:w [ bookmark = { } ] {#3}   % counts, and opens the structure of the part
    \tl_gset:Ne \g_dbf_part_tl { \exp_not:n { \dbftalkpartname {} ~ } \thesection : ~ \exp_not:n {#2} }
    \group_begin:
      \tl_set:Nn \l_dbf_name_tl {#3}
      \tl_set:Nn \l_dbf_short_name_tl {#2}
      \exp_args:Ne \property_record:nn { dbf/part/\thesection } { dbf/name , dbf/short-name }
      \dbf_slide_keys:n { }
      \dbf_new_stage:n { \dbf_part_slide:n {#3} }
    \group_end:
  }
\RenewDocumentCommand \subsection { s O { } m }
  { \msg_error:nne { dbftalk } { no-level } { \token_to_str:N \subsection } }
\RenewDocumentCommand \subsubsection { s O { } m }
  { \msg_error:nne { dbftalk } { no-level } { \token_to_str:N \subsubsection } }
\int_new:N \l_dbf_parts_int
\cs_new_protected:Npn \dbf_part_slide:n #1
  {
    \int_set:Nn \l_dbf_parts_int { \int_max:nn { \c@section } { \property_ref:nn { dbf/talk } { dbf/parts } } }
    \dbf_register_opening:V \g_dbf_part_tl
    \use:c { dbf_part_ \l_dbf_look_tl :n } {#1}
    \dbf_slide_number:
  }

% The ring counts the parts of the talk, and the number in it says the same in words.
\clist_new:N \l_dbf_ring_clist
\cs_new_protected:Npn \dbf_part_ring:n #1
  {
    \dbf_count_ring:
    \exp_args:Ne \dbf_background:n { \exp_not:n { \dbf_draw_ring:nn { section } } { \l_dbf_ring_clist } }
    \dbf_box_set:Nnn \l_dbf_words_box { \dbf_slide:n { right } - \dbf_slide:n { begin.words } }
      {
        \skip_zero:N \parskip
        \dbfheadingfont \color { dbf-heading }
        \dbf_large_type:nnn { { large } { 2 } } { talk } {#1}
        \dbf_title:nn { H1 } {#1}
      }
    \dbf_place:nnn { \dbf_slide:n { begin.words } } { \dbf_slide:n { places.sectionBaseline } - \box_ht:N \l_dbf_words_box }
      { \box_use_drop:N \l_dbf_words_box }
    \tag_struct_begin:n { tag = P }
    \tagpdfparaOff
    \dbf_words:nnnnnn { \dbf_slide:n { counter.words } }
      { \dbf_slide:n { places.sectionBaseline } - \dbf_baseline:nn { number } { number } }
      { 180bp } { number } { number }
      {
        \dbf_number_font: \color { dbf-heading } \dbf_align_lines:
        \noindent \dbf_mc:n { \thesection \dbf_spoken_space: }
      }
    \dbf_words:nnnnnn { \dbf_slide:n { counter.words } } { \dbf_slide:n { counter.y } } { 180bp } { body } { single }
      {
        \color { dbf-text-muted }
        \noindent \dbf_mc:n { \dbftalkofname {} ~ \int_use:N \l_dbf_parts_int {} ~ \dbftalkpartsname }
      }
    \tagpdfparaOn
    \tag_struct_end:
  }
% The colours of the nine segments, from the upper end of the ring: parts that are over, the one that
% begins, and those to come. The last part ends in the yellow of the logo. The design system has shares for
% two, three and four parts; with more, only the number counts.
\cs_new_protected:Npn \dbf_count_ring:
  {
    \clist_clear:N \l_dbf_ring_clist
    \exp_args:NNe \clist_set:Nn \l_tmpa_clist { \dbf_slide:n { shares.\int_use:N \l_dbf_parts_int } }
    \clist_if_empty:NTF \l_tmpa_clist
      { \prg_replicate:nn { 9 } { \clist_put_right:Nn \l_dbf_ring_clist { quiet } } }
      {
        \int_zero:N \l_tmpa_int
        \clist_map_inline:Nn \l_tmpa_clist
          {
            \int_incr:N \l_tmpa_int
            \prg_replicate:nn {##1}
              {
                \clist_put_right:Ne \l_dbf_ring_clist
                  {
                    \int_compare:nNnTF \l_tmpa_int < \c@section { done }
                      { \int_compare:nNnTF \l_tmpa_int = \c@section { ornament } { quiet } }
                  }
              }
          }
      }
  }

% Line by line, all parts of the talk stand on the slide, each with its number beside a stripe that runs in
% from the left edge: above the part that begins what is over, below it what follows. That part has the
% largest letters and the largest stripe, so nobody has to tell the colours apart. Its number and its name
% are the title, so screen readers say them first, then the other parts and then the number of the slide.
\dim_new:N \l_dbf_middle_dim
\seq_new:N \l_dbf_middles_seq
\cs_new_protected:Npn \dbf_part_lines:n #1
  {
    \tl_if_empty:eTF { \dbf_part_token:n { steps } }
      { \dbf_part_alone:n {#1} }
      {
        \dbf_part_middles:
        \int_step_inline:nn { \l_dbf_parts_int } { \dbf_part_stripe:n {##1} }
        \dbf_part_now:n {#1}
        \tag_struct_begin:n { tag = L , attribute-class = enumerate }
        \int_step_inline:nn { \l_dbf_parts_int }
          { \int_compare:nNnF {##1} = \c@section { \dbf_part_other:n {##1} } }
        \tag_struct_end:
      }
  }
% What the design system says for this number of parts: two to six.
\cs_new:Npn \dbf_part_token:n #1 { \dbf_slide:n { lines.#1.\int_use:N \l_dbf_parts_int } }
\cs_new:Npn \dbf_part_kind:n #1 { \int_compare:nNnTF {#1} = \c@section { now } { other } }
\cs_new:Npn \dbf_part_height:n #1 % of the stripe of a part
  { \int_compare:nNnTF {#1} = \c@section { \dbf_part_token:n { heights } } { \dbf_slide:n { lines.stripes.other.h } } }
\cs_new:Npn \dbf_part_middle:n #1 { \seq_item:Nn \l_dbf_middles_seq {#1} + \l_dbf_middle_dim }

% The stripes stand equally far apart, a little further beside the part that begins, and the list stands in
% the middle of its place.
\cs_new_protected:Npn \dbf_part_middles:
  {
    \dim_zero:N \l_dbf_middle_dim
    \seq_clear:N \l_dbf_middles_seq
    \int_step_inline:nn { \l_dbf_parts_int }
      {
        \int_compare:nNnT {##1} > { 1 }
          { \dim_add:Nn \l_dbf_middle_dim { \dbf_part_token:n { steps } } }
        \bool_lazy_and:nnT
          { \int_compare_p:nNn {##1} > { 1 } }
          { \int_compare_p:n { \c@section <= ##1 <= \c@section + 1 } }
          { \dim_add:Nn \l_dbf_middle_dim { \dbf_slide:n { lines.more } } }
        \seq_put_right:Ne \l_dbf_middles_seq { \dim_use:N \l_dbf_middle_dim }
      }
    \dim_set:Nn \l_dbf_middle_dim
      {
        \dbf_slide:n { lines.places.list }
        - ( \l_dbf_middle_dim + \dbf_part_height:n { \l_dbf_parts_int } / 2 - \dbf_part_height:n { 1 } / 2 ) / 2
      }
  }
\cs_new_protected:Npn \dbf_part_stripe:n #1
  {
    \exp_args:Ne \dbf_background:n
      {
        \exp_not:N \dbf_draw_stage_stripe:nnnn
          {
            \int_compare:nNnTF {#1} < \c@section { done }
              { \int_compare:nNnTF {#1} = \c@section { ornament } { quiet } }
          }
          { \dbf_slide:n { lines.stripes.\dbf_part_kind:n {#1}.w } }
          { \dbf_part_height:n {#1} }
          { \dim_eval:n { \dbf_part_middle:n {#1} } }
      }
  }

% All names begin on one edge, also the second line of a long one and a quotation mark: outside of it stand
% the numbers.
\box_new:N \l_dbf_number_box
\tl_new:N \l_dbf_part_size_tl
\cs_new:Npn \dbf_part_line: { \str_if_eq:VnTF \l_dbf_part_size_tl { title } { title } { talk } }
\cs_new:Npn \dbf_part_name_left: { \dbf_slide:n { lines.begin } + \dbf_part_token:n { numbers } }
\cs_new_protected:Npn \dbf_part_now:n #1
  {
    \tl_set:Ne \l_dbf_part_size_tl { \dbf_part_token:n { names } }
    \tag_struct_begin:n { tag = H1 }
    \dbf_box_set:Nnn \l_dbf_number_box { \dbf_part_token:n { numbers } }
      {
        \tagpdfparaOff
        \skip_zero:N \parskip
        \dbf_type:nn { \l_dbf_part_size_tl } { \dbf_part_line: }
        \dbfheadingfont \color { dbf-heading } \dbf_align_lines:
        \noindent \dbf_mc:n { \thesection \dbf_spoken_space: }
      }
    \dbf_box_set:Nnn \l_dbf_words_box { \dbf_slide:n { right } - ( \dbf_part_name_left: ) }
      {
        \skip_zero:N \parskip
        \dbf_keep_marks_inside:
        \dbfheadingfont \color { dbf-heading }
        \dbf_large_type:nnn { { \l_dbf_part_size_tl } { 2 } } { \dbf_part_line: } {#1}
        \dbf_keep_below:
        \dbf_balance:nn { \hsize } {#1}
        \dbf_title_lines:n {#1}
      }
    \tag_struct_end:
    \dim_set:Nn \l_tmpa_dim { \dbf_beside_top:n { \dbf_part_middle:n { \c@section } } }
    \dbf_place:nnn { \dbf_slide:n { lines.begin } } { \l_tmpa_dim } { \box_use_drop:N \l_dbf_number_box }
    \dbf_place:nnn { \dbf_part_name_left: } { \l_tmpa_dim } { \box_use_drop:N \l_dbf_words_box }
  }

% The names of all parts are known from the last run. A long one stands in the list in its short form. They
% are read back as they are: font commands such as \textbf cannot be expanded.
\msg_new:nnnn { dbftalk } { long-name }
  { The~name~"#1"~needs~more~than~one~line~in~the~list~of~parts. }
  { Give~the~part~a~short~name:~\token_to_str:N \section [short]\c_left_brace_str long\c_right_brace_str }
\seq_new:N \g_dbf_long_names_seq   % the numbers of the parts whose names the class has warned about
\cs_new_protected:Npn \dbf_part_other:n #1
  {
    \protected@edef \l_dbf_name_tl { \property_ref:nn { dbf/part/#1 } { dbf/name } }
    \dbf_part_name_fits:F
      {
        \protected@edef \l_dbf_name_tl { \property_ref:nn { dbf/part/#1 } { dbf/short-name } }
        \dbf_part_name_fits:F
          {
            \seq_if_in:NnF \g_dbf_long_names_seq {#1}
              {
                \seq_gput_right:Nn \g_dbf_long_names_seq {#1}
                \dbf_plain_text:n { \l_dbf_name_tl }
                \msg_warning:nnV { dbftalk } { long-name } \l_dbf_plain_tl
              }
          }
      }
    \tag_struct_begin:n { tag = LI }
    \dbf_words_beside:nnnnnn { \dbf_slide:n { lines.begin } } { \dbf_part_middle:n {#1} }
      { \dbf_part_token:n { numbers } } { body } { title }
      { \color { dbf-text-muted } \dbf_align_lines: \dbf_tagged:nn { tag = Lbl } { #1 \dbf_spoken_space: } }
    \dbf_words_beside:nnnnnn { \dbf_part_name_left: } { \dbf_part_middle:n {#1} }
      { \dbf_slide:n { right } - ( \dbf_part_name_left: ) } { body } { title }
      {
        \color { dbf-text-muted } \dbf_align_lines: \dbf_keep_marks_inside: \dbf_repeated_name:
        \dbf_tagged:nn { tag = LBody } { \l_dbf_name_tl }
      }
    \tag_struct_end:
  }
\prg_new_protected_conditional:Npnn \dbf_part_name_fits: { F }
  {
    \group_begin:
      \SuspendTagging { \dbf_part_name_fits:F }
      \hbox_set:Nn \l_tmpa_box { \dbf_type:nn { body } { title } \dbf_repeated_name: \l_dbf_name_tl }
      \ResumeTagging { \dbf_part_name_fits:F }
      \dim_compare:nNnTF { \box_wd:N \l_tmpa_box } > { \dbf_slide:n { right } - ( \dbf_part_name_left: ) }
        { \group_end: \prg_return_false: }
        { \group_end: \prg_return_true: }
  }

% With more than six parts, only the one that begins has room, and below it stands how many there are.
\cs_new_protected:Npn \dbf_part_alone:n #1
  {
    \exp_args:Ne \dbf_background:n
      {
        \exp_not:N \dbf_draw_stage_stripe:nnnn { ornament } { \dbf_slide:n { lines.stripes.now.w } }
          { \dbf_slide:n { lines.stripes.now.h } } { \dbf_slide:n { lines.places.list } }
      }
    \dbf_words_beside:nnnnnn { \dbf_slide:n { lines.begin } } { \dbf_slide:n { lines.places.list } }
      { \dbf_slide:n { right } - \dbf_slide:n { lines.begin } } { large } { talk }
      {
        \dbf_keep_marks_inside:
        \dbfheadingfont \color { dbf-heading }
        \dbf_large_type:nnn { { large } { 2 } } { talk } {#1}
        \dbf_title:nn { H1 } {#1}
      }
    \dbf_words_set:Nnnnn \l_dbf_words_box { \dbf_slide:n { right } - \dbf_slide:n { lines.begin } } { body } { single }
      {
        \color { dbf-text-muted }
        \dbf_tagged:nn { tag = P }
          { \dbftalkpartname {} ~ \thesection {} ~ \dbftalkofname {} ~ \int_use:N \l_dbf_parts_int }
      }
    \dbf_place_below:Nnnn \l_dbf_words_box { \dbf_slide:n { lines.begin } } { \dbf_slide:n { lines.places.count } }
      { \dbf_slide:n { captions } }
  }

% --- A quotation

% \begin{pullquote}{who said it} „…“ \end{pullquote}: a slide of its own.
\NewDocumentEnvironment { pullquote } { O { } m +b }
  {
    \group_begin:
      \tl_if_blank:nT {#2} { \msg_error:nn { dbf } { quote-source } }
      \dbf_slide_keys:n {#1}
      \dbf_new_stage:n
        {
          \dbf_register_content:n {#3}
          \use:c { dbf_quotation_ \l_dbf_look_tl :nn } {#2} {#3}
          \dbf_slide_foot:
        }
    \group_end:
  }
  { }
% With its foot, the ring becomes the speech bubble of the logo, because somebody else speaks here. Below it
% is room for one line. More lines stay legible: they move up as far as the number of the slide needs.
\cs_new_protected:Npn \dbf_quotation_ring:nn #1#2 % who said it, words
  {
    \dbf_background:n
      {
        \dbf_draw_ring:nn { quotation } { \dbf_slide:n { rings.quotation.fills } }
        \color { dbf-stage-\dbf_slide:n { rings.quotation.foot } }
        \dbf_background_picture:nnnn
          { \dbf_slide:n { rings.quotation.cx } - \dbf_slide:n { rings.quotation.d } / 2 }
          { \dbf_slide:n { rings.quotation.cy } - \dbf_slide:n { rings.quotation.d } / 2 }
          { width = \dbf_slide:n { rings.quotation.d } } { motifs/ring-foot }
      }
    \tag_struct_begin:n { tag = BlockQuote }
    \dbf_words_above:nnnnnnn { \dbf_slide:n { begin.quotation } }
      { \dbf_slide:n { right } - \dbf_slide:n { begin.quotation } } { \dbf_slide:n { places.quotationEnd } }
      { { huge } { 2 } , { large } { 3 } } { quotation } { H2 } {#2}
    \tag_struct_end:
    \dbf_words_set:Nnnnn \l_dbf_words_box { \c_dbf_width_dim } { body } { single }
      { \bfseries \color { dbf-text } \dbf_tagged:nn { tag = P } {#1} }
    \dbf_check_room:nn { \dbf_slide:n { places.source } + \box_ht_plus_dp:N \l_dbf_words_box }
      { \dbf_slide:n { captions } }
    \dbf_place_below:Nnnn \l_dbf_words_box { \dbf_text_left: } { \dbf_slide:n { places.source } }
      { \dbf_slide:n { places.footer } }
  }
% Line by line, the quotation takes the whole width: its first mark stands at the margin. A stripe leads to
% the line that says where it comes from.
\cs_new_protected:Npn \dbf_quotation_lines:nn #1#2
  {
    \dbf_background:n
      {
        \dbf_draw_stage_stripe:nnnn { ornament } { \dbf_slide:n { lines.stripes.origin.w } }
          { \dbf_slide:n { lines.stripes.origin.h } } { \dbf_slide:n { lines.places.origin } }
      }
    \tag_struct_begin:n { tag = BlockQuote }
    \dbf_words_above:nnnnnnn { \dbf_text_left: + \dbf_slide:n { hang.quotation } \g_dbf_large_dim }
      { \c_dbf_width_dim - \fp_to_dim:n { \dbf_slide:n { hang.quotation } * \dbf_slide:n { size.huge } } }
      { \dbf_slide:n { lines.places.quotationEnd } }
      { { huge } { 3 } , { large } { 4 } } { quotation } { H2 } {#2}
    \tag_struct_end:
    \dbf_words_beside:nnnnnn { \dbf_slide:n { lines.begin } } { \dbf_slide:n { lines.places.origin } }
      { \dbf_slide:n { right } - \dbf_slide:n { lines.begin } } { body } { single }
      { \bfseries \color { dbf-text } \dbf_tagged:nn { tag = P } {#1} }
    \dbf_check_room:nn { \g_dbf_end_dim } { \dbf_slide:n { captions } }
  }

% --- The closing slide

% \closing{the sentence that shall stay}: it is on the wall while people ask questions. Slides after it are
% for reading and belong to no part. If an address needs two lines, the association moves up a little.
\box_new:N \l_dbf_association_box
\NewDocumentCommand \closing { O { } m }
  {
    \UseTaggingSocket { sec/end } { \toclevel@section }
    \tl_gclear:N \g_dbf_part_tl
    \group_begin:
      \dbf_slide_keys:n {#1}
      \dbf_new_stage:n
        {
          \dbf_background:n
            {
              \dbf_background_picture:nnnn { \dbf_text_left: } { \dbf_slide:n { logo.y } }
                { width = \dbf_slide:n { logo.w } } { logo/logo-dark }
            }
          \dbf_register_opening:n {#2}
          \dbf_words:nnnnnn { \dbf_slide:n { begin.words } } { \dbf_slide:n { closing.statement } }
            { \dbf_slide:n { right } - \dbf_slide:n { begin.words } } { large } { statement }
            {
              \dbfheadingfont \color { dbf-heading }
              \dbf_large_type:nnn { { large } { 3 } } { statement } {#2}
              \dbf_title:nn { H1 } {#2}
            }
          \dbf_words_set:Nnnnn \l_dbf_association_box { \dbf_slide:n { right } - \dbf_slide:n { begin.words } }
            { body } { source }
            {
              \color { dbf-text }
              { \bfseries \dbf_tagged:nn { tag = P } { \c_dbf_association_tl } }
              \tl_if_empty:NF \g_dbf_doc_website_tl
                { \dbf_tagged:nn { tag = P } { \dbf_short_link:nN { } \g_dbf_doc_website_tl } }
              \tl_if_empty:NF \g_dbf_doc_email_tl
                { \dbf_tagged:nn { tag = P } { \dbf_short_link:nN { mailto: } \g_dbf_doc_email_tl } }
            }
          \dbf_words_set:Nnnnn \l_dbf_words_box { \dbf_slide:n { right } - \dbf_slide:n { begin.words } }
            { label } { source }
            { \color { dbf-text } \dbf_slides_address: }
          \dbf_place_below:Nnnn \l_dbf_association_box { \dbf_slide:n { begin.words } }
            { \dbf_slide:n { closing.association } }
            { \dbf_slide:n { captions } - \box_ht_plus_dp:N \l_dbf_words_box - \c_dbf_least_gap_dim }
          \dbf_place_below:Nnnn \l_dbf_words_box { \dbf_slide:n { begin.words } } { \dbf_slide:n { closing.slides } }
            { \dbf_slide:n { captions } }
          \dbf_check_room:nn { \g_dbf_end_dim } { \dbf_slide:n { captions } }
        }
    \group_end:
  }

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 13  Names in two languages
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

\addto \captionsngerman
  {
    \cs_set_nopar:Npn \dbftalkpartname { Teil }
    \cs_set_nopar:Npn \dbftalkofname { von }
    \cs_set_nopar:Npn \dbftalkpartsname { Teilen }
    \cs_set_nopar:Npn \dbftalkslidesname { Folien }
    \cs_set_nopar:Npn \dbftalkvaluesname { Alle~Werte~zu~Folie }
    \cs_set_nopar:Npn \dbftalkallvaluesname { Alle~Werte~auf~Folie }
  }
\exp_args:Nc \addto { captions \g_dbf_english_tl }
  {
    \cs_set_nopar:Npn \dbftalkpartname { Part }
    \cs_set_nopar:Npn \dbftalkofname { of }
    \cs_set_nopar:Npn \dbftalkpartsname { parts }
    \cs_set_nopar:Npn \dbftalkslidesname { Slides }
    \cs_set_nopar:Npn \dbftalkvaluesname { All~values~for~slide }
    \cs_set_nopar:Npn \dbftalkallvaluesname { All~values~on~slide }
  }
% The word for \autoref: "Folie 5".
\addto \extrasngerman { \cs_set_nopar:Npn \frameautorefname { Folie } \cs_set_nopar:Npn \slideautorefname { Folie } }
\exp_args:Nc \addto { extras \g_dbf_english_tl }
  { \cs_set_nopar:Npn \frameautorefname { Slide } \cs_set_nopar:Npn \slideautorefname { Slide } }

\endinput
