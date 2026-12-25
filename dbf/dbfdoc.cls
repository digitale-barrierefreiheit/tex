%% dbfdoc.cls – reports and other documents of Digitale Barrierefreiheit e.V.
%% SPDX-License-Identifier: MIT
%%
%% The class puts the design system of the association (repository design-system) on paper and
%% writes PDF files that people can use with a screen reader (PDF/UA-1). The manual says how to use it
%% (manual/handbuch.pdf in German, manual/manual.pdf in English); sample/musterdokument.pdf shows
%% every element. What it shares with the class for presentations, dbftalk, is in dbfcommon.sty.
%%
%% Layout of this file:
%%   1  Beginning             8  Headings
%%   2  Options               9  Contents
%%   3  Base class, packages 10  Paragraph-like elements, lists and footnotes
%%   4  Type scale           11  Pictures, tables and their captions
%%   5  Typefaces            12  Boxes and lists of the design system
%%   6  Page layout          13  Title page and other special pages
%%   7  Helpers              14  Names in two languages
%%                           15  Inks for the print shop
%%
%% Tagging: the LaTeX kernel tags paragraphs, lists, tables, pictures and links by itself. Where
%% this class draws something of its own it uses the kernel's tagging sockets or opens a structure
%% by hand. Everything that only decorates is an artifact, which screen readers skip.

\NeedsTeXFormat{LaTeX2e}[2025-11-01]
\ProvidesExplClass {dbfdoc} {2026-12-25} {0.2.1} {Documents of Digitale Barrierefreiheit e.V.}

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 1  Beginning
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

\tl_const:Nn \c_dbf_class_tl { dbfdoc }
\RequirePackage { dbfstart }
\dbf_load_lua:n { dbfdoc.lua }

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 2  Options
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

\tl_new:N   \l_dbf_edition_tl         % normal, clear, large, easy
\tl_new:N   \l_dbf_font_tl            % facit, inter, literata
\tl_new:N   \l_dbf_facit_path_tl
\bool_new:N \l_dbf_print_bool
\bool_new:N \l_dbf_cmyk_bool
\tl_new:N   \l_dbf_profile_tl
\bool_new:N \l_dbf_twoside_bool
\bool_new:N \l_dbf_openright_bool
\tl_new:N   \l_dbf_title_style_tl
\tl_new:N   \l_dbf_chapter_style_tl
\tl_new:N   \l_dbf_chapter_default_tl

\keys_define:nn { dbfdoc }
  {
    % The size of the text. "clear" is for readers with low vision, "large" is large print, "easy"
    % is for Leichte Sprache.
    edition .choices:nn = { normal , clear , large , easy }
      { \tl_set_eq:NN \l_dbf_edition_tl \l_keys_choice_tl } ,
    edition .initial:n = normal ,
    edition .usage:n = load ,
    % Facit is the typeface for print and for the PDF files of printed matter; Inter is the one for
    % documents that people only read on a screen. Literata has serifs: for books, long reports and
    % editorial pieces in print and PDF (decision D-029 of the design system).
    font .choices:nn = { facit , inter , literata } { \tl_set_eq:NN \l_dbf_font_tl \l_keys_choice_tl } ,
    font .initial:n = facit ,
    font .usage:n = load ,
    facit-path .tl_set:N = \l_dbf_facit_path_tl ,
    facit-path .usage:n = load ,
    % For the print shop: both sides of the paper, 3 mm bleed. With "cmyk", all colours are inks as well
    % (section 15). The profile describes the paper and the press.
    print .choices:nn = { false , true , cmyk }
      {
        \bool_set:Nn \l_dbf_print_bool { \int_compare_p:nNn \l_keys_choice_int > 1 }
        \bool_set:Nn \l_dbf_cmyk_bool { \int_compare_p:nNn \l_keys_choice_int = 3 }
        \bool_if:NT \l_dbf_print_bool { \bool_set_true:N \l_dbf_twoside_bool }
      } ,
    print .default:n = true ,
    print .usage:n = load ,
    print-profile .tl_set:N = \l_dbf_profile_tl ,
    print-profile .initial:n = FOGRA39L_coated.icc ,
    print-profile .usage:n = load ,
    twoside .bool_set:N = \l_dbf_twoside_bool ,
    twoside .usage:n = load ,
    % For books: chapters start on right pages only. In a report this leaves too many empty pages.
    openright .code:n =
      {
        \bool_set:Nn \l_dbf_openright_bool { \str_if_eq_p:nn {#1} { true } }
        \bool_if:NT \l_dbf_openright_bool { \bool_set_true:N \l_dbf_twoside_bool }
      } ,
    openright .default:n = true ,
    openright .usage:n = load ,
    title .choices:nn = { white , navy , picture , official , compact }
      { \tl_set_eq:NN \l_dbf_title_style_tl \l_keys_choice_tl } ,
    title .initial:n = white ,
    chapter .choices:nn = { plain , ring , band , navy , picture }
      { \tl_set_eq:NN \l_dbf_chapter_default_tl \l_keys_choice_tl } ,
    chapter .initial:n = plain ,
  }
\ProcessKeyOptions [ dbfdoc ]
\NewDocumentCommand \dbfdocsetup { m } { \keys_set:nn { dbfdoc } {#1} }

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 3  Base class and packages
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

\PassOptionsToClass { a4paper , titlepage , fleqn } { book }
\PassOptionsToClass { openany } { book }   % where chapters start is decided in section 6
\bool_if:NTF \l_dbf_twoside_bool
  { \PassOptionsToClass { twoside } { book } }
  { \PassOptionsToClass { oneside } { book } }
\LoadClass { book }

\RequirePackage { geometry }
\RequirePackage { array }
\RequirePackage { tabularx }
\RequirePackage { longtable }
\PassOptionsToPackage { fleqn } { amsmath }
\RequirePackage [ math-style=ISO , warnings-off={mathtools-colon,mathtools-overbracket} ] { unicode-math }
% In a file for the print shop (section 15), nothing may react to a click. The package bookmark then
% ignores its commands and says so with a warning, which is of no use here.
\bool_if:NT \l_dbf_cmyk_bool
  {
    \PassOptionsToPackage { bookmarks = false } { hyperref }
    \PassOptionsToPackage { draft } { bookmark }
    \cs_new_eq:NN \dbf_warning:nn \PackageWarningNoLine
    \AddToHook { package/bookmark/before } { \cs_set_eq:NN \PackageWarningNoLine \use_none:nn }
    \AddToHook { package/bookmark/after } { \cs_set_eq:NN \PackageWarningNoLine \dbf_warning:nn }
  }
\RequirePackage { dbfcommon }

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 4  Type scale
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Every length of the layout depends on the size of the text, so that all editions share one code.
\dim_new:N \l_dbf_note_dim    % size of footnotes
\tl_new:N  \l_dbf_leading_tl
\str_case:VnF \l_dbf_edition_tl
  {
    { clear }
      {
        \dim_set:Nn \l_dbf_base_dim { \dbf_token:n { print.size.body-inclusive } }
        \dim_set:Nn \l_dbf_note_dim { 12bp }
        \tl_set:Nn \l_dbf_leading_tl { 1.5 }
      }
    { large }
      {
        \dim_set:Nn \l_dbf_base_dim { \dbf_token:n { print.size.large-print } }
        \dim_set:Nn \l_dbf_note_dim { 16bp }
        \tl_set:Nn \l_dbf_leading_tl { 1.5 }
      }
    { easy }
      {
        \dim_set:Nn \l_dbf_base_dim { \dbf_token:n { print.size.easy-language } }
        \dim_set:Nn \l_dbf_note_dim { 14bp }
        \tl_set:Nn \l_dbf_leading_tl { 1.5 }
      }
  }
  {
    \dim_set:Nn \l_dbf_base_dim { \dbf_token:n { print.size.body } }
    \dim_set:Nn \l_dbf_note_dim { \dbf_token:n { print.size.footnote } }
    \tl_set:Ne \l_dbf_leading_tl { \dbf_token:n { text.line-height.print-body } }
  }
\dim_set:Nn \l_dbf_line_dim { \fp_to_dim:n { \l_dbf_leading_tl * \l_dbf_base_dim } }

% Two sizes between those of the type scale, for titles with long words only.
\dbfsettoken { ratio.title } { 3.913 }      % 45 pt in the normal edition
\dbfsettoken { ratio.h1-small } { 2.9565 }  % 34 pt
% Large type does not grow along with larger text: it is legible already, and long words would no
% longer fit into the line. So each size has an upper limit, given as the size of the text it goes
% with. Titles on title pages have the same size in all editions.
\cs_new_protected:Npn \dbf_limit_size:nn #1#2 % size, limit
  {
    \dbfsettoken { ratio.#1 }
      {
        \fp_eval:n
          { round ( \dbf_token:n { ratio.#1 } * min ( 1 , \dim_to_fp:n {#2} / \dim_to_fp:n { \l_dbf_base_dim } ) , 4 ) }
      }
  }
\dbf_limit_size:nn { display } { 11.5bp }
\dbf_limit_size:nn { title } { 11.5bp }
\dbf_limit_size:nn { h1 } { 14bp }
\dbf_limit_size:nn { h1-small } { 14bp }
\dbf_limit_size:nn { h2 } { 15bp }
\dbf_limit_size:nn { figure } { 14bp }

% The sizes by their names in the design system, e.g. \dbf_size:n { lead }.
\cs_new_protected:Npn \dbf_size:n #1
  {
    \dbf_size:ee { \dbf_token:n { ratio.#1 } }
      {
        \str_case:nnF {#1}
          {
            { display } { \dbf_token:n { text.line-height.display } }
            { figure }  { 1 }
            { lead }    { \dbf_token:n { text.line-height.lead } }
            { small }   { \l_dbf_leading_tl }
          }
          { \dbf_token:n { text.line-height.heading } }
      }
  }

% White letters on a dark ground look thinner and closer together than dark ones on white. Small type
% is therefore a tenth larger there, with 2 % more space between the letters. The command follows the
% choice of a font.
\bool_new:N \l_dbf_dark_bool   % the ground is dark
\cs_new_protected:Npn \dbf_light_type:
  {
    \bool_if:NT \l_dbf_dark_bool
      {
        \fontsize { \fp_eval:n { 1.1 * \f@size } } { \dim_eval:n { 1.1\baselineskip } } \selectfont
        \addfontfeatures { LetterSpace = 2 }
      }
  }

% The size commands of LaTeX. Nothing is smaller than a footnote.
\cs_new_protected:Npn \dbf_display_skips:
  {
    \abovedisplayskip = .5\l_dbf_line_dim plus 2pt
    \belowdisplayskip = \abovedisplayskip
    \abovedisplayshortskip = \abovedisplayskip
    \belowdisplayshortskip = \abovedisplayskip
  }
\cs_set_protected:Npn \normalsize
  { \@setfontsize \normalsize { \l_dbf_base_dim } { \l_dbf_line_dim } \dbf_display_skips: }
\cs_set_protected:Npn \small
  {
    \@setfontsize \small
      { \fp_to_dim:n { \dbf_token:n { ratio.small } * \l_dbf_base_dim } }
      { \fp_to_dim:n { \dbf_token:n { ratio.small } * \l_dbf_line_dim } }
    \dbf_display_skips:
  }
\cs_set_protected:Npn \footnotesize
  {
    \@setfontsize \footnotesize { \l_dbf_note_dim } { \fp_to_dim:n { \l_dbf_leading_tl * \l_dbf_note_dim } }
    \dbf_display_skips:
  }
\cs_set_eq:NN \scriptsize \footnotesize
\cs_set_eq:NN \tiny \footnotesize
\cs_set_protected:Npn \large { \dbf_size:n { lead } }
\cs_set_protected:Npn \Large { \dbf_size:n { h3 } }
\cs_set_protected:Npn \LARGE { \dbf_size:n { h2 } }
\cs_set_protected:Npn \huge  { \dbf_size:n { h1 } }
\cs_set_protected:Npn \Huge  { \dbf_size:n { display } }
\normalsize
% The colour in force here is the one that \normalcolor returns to.
\color { dbf-text }

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 5  Typefaces
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Not everyone may use Facit. Inter is fine then, in print, too: so this is a note, not a warning.
\msg_new:nnn { dbfdoc } { facit-missing }
  {
    The~typeface~Facit~was~not~found,~so~the~document~is~set~in~Inter.\\
    If~you~have~Facit,~put~its~files~into~a~folder~"fonts"~beside~the~document,~or~name~their~
    folder:~\token_to_str:N \documentclass [facit-path=...]\c_left_brace_str dbfdoc\c_right_brace_str.
  }

% Readers with low vision and readers of Leichte Sprache get letters without serifs in any case.
% Beside Literata, Facit remains the typeface for running heads and labels.
\msg_new:nnn { dbfdoc } { serif-edition }
  { Literata~is~not~for~large~type~and~Leichte~Sprache;~the~edition~"#1"~is~set~without~serifs. }
\bool_new:N \l_dbf_serif_bool
\str_if_eq:VnT \l_dbf_font_tl { literata }
  {
    \str_if_eq:VnTF \l_dbf_edition_tl { normal }
      { \bool_set_true:N \l_dbf_serif_bool }
      { \msg_warning:nnV { dbfdoc } { serif-edition } \l_dbf_edition_tl }
    \tl_set:Nn \l_dbf_font_tl { facit }
  }

\tl_new:N \l_dbf_facit_folder_tl
\tl_new:N \l_dbf_facit_name_tl   % "Facit" and the character that follows it in the file names
\str_if_eq:VnT \l_dbf_font_tl { facit }
  {
    \lua_now:e
      {
        dbf.find_facit
          (
            {
              "\lua_escape:e { \l_dbf_facit_path_tl }" ,
              "fonts" , "../fonts" ,
              "\lua_escape:e { \c_dbf_folder_tl }fonts" ,
              "\lua_escape:e { \c_dbf_folder_tl }../../design-system/brand/fonts/facit" ,
            } ,
            "l_dbf_facit_folder_tl" , "l_dbf_facit_name_tl"
          )
      }
    \tl_if_empty:NT \l_dbf_facit_folder_tl
      {
        \bool_if:NF \l_dbf_serif_bool { \msg_note:nn { dbfdoc } { facit-missing } }
        \tl_set:Nn \l_dbf_font_tl { inter }
      }
  }

% The two typefaces write their weights differently: Semibold and SemiBold.
\cs_new:Npn \dbf_inter_weight:n #1
  { \str_case:nnF {#1} { { Semibold } { SemiBold } { Extrabold } { ExtraBold } } {#1} }
\str_if_eq:VnTF \l_dbf_font_tl { facit }
  {
    \cs_new_protected:Npn \dbf_set_font:Nnn #1#2#3 % command, upright weight, bold weight
      {
        \exp_args:Nee #1 { \l_dbf_facit_name_tl #2 }
          {
            Path = \l_dbf_facit_folder_tl ,
            Extension = .otf ,
            UprightFont = * ,
            ItalicFont = \str_if_eq:nnTF {#2} { Regular } { \l_dbf_facit_name_tl Italic } { *Italic } ,
            BoldFont = \l_dbf_facit_name_tl #3 ,
            BoldItalicFont = \l_dbf_facit_name_tl #3Italic ,
            Numbers = { Lining , Proportional } ,
            % The new l would not join an f, so the other letters do not join either: no ligatures.
            % "TeX" makes a dash of two hyphens.
            Ligatures = { CommonOff , TeX } ,
            WordSpace = { 1 , 0 , 0 } ,  % in ragged text all spaces between words are equal
            RawFeature = { +dbfl } ,
            UprightFeatures = { RawFeature = { fallback=dbf\dbf_inter_weight:n {#2} } } ,
            BoldFeatures = { RawFeature = { fallback=dbf\dbf_inter_weight:n {#3} } }
          }
      }
  }
  {
    \cs_new_protected:Npn \dbf_set_font:Nnn #1#2#3
      {
        \exp_args:Nee #1 { Inter-\dbf_inter_weight:n {#2} }
          {
            Extension = .otf ,
            % Facit is 1.09 times as large as Inter where both look the same size.
            Scale = \fp_eval:n { round ( 1 / \dbf_token:n { font.print-size-factor } , 4 ) } ,
            UprightFont = * ,
            ItalicFont = \str_if_eq:nnTF {#2} { Regular } { Inter-Italic } { *Italic } ,
            BoldFont = Inter-\dbf_inter_weight:n {#3} ,
            BoldItalicFont = Inter-\dbf_inter_weight:n {#3} Italic ,
            Ligatures = { CommonOff , TeX } ,
            WordSpace = { 1 , 0 , 0 } ,
            RawFeature = { \c_dbf_inter_features_tl }
          }
      }
  }

% Text: Regular, with Semibold as the emphasis. Headings: Bold, with Extrabold above it.
\cs_new_protected:Npn \dbf_main_font:nn #1#2 { \setmainfont {#1} [#2] \setsansfont {#1} [#2] }
\cs_new_protected:Npn \dbf_heading_font:nn #1#2 { \newfontfamily \dbfheadingfont {#1} [#2] }
\dbf_set_font:Nnn \dbf_main_font:nn { Regular } { Semibold }
\dbf_set_font:Nnn \dbf_heading_font:nn { Bold } { Extrabold }

% Literata comes with this class, always in the design for text: the hairlines of the designs for
% large sizes are hard to see. It is as large as Facit, and Bold is its heaviest weight.
\bool_if:NT \l_dbf_serif_bool
  {
    \cs_new_protected:Npn \dbf_set_serif:Nnn #1#2#3 % command, upright weight, bold weight
      {
        \exp_args:Nee #1 { Literata-#2 }
          {
            Path = \c_dbf_folder_tl literata/ ,
            Extension = .ttf ,
            UprightFont = * ,
            ItalicFont = \str_if_eq:nnTF {#2} { Regular } { Literata-Italic } { *Italic } ,
            BoldFont = Literata-#3 ,
            BoldItalicFont = Literata-#3Italic ,
            Numbers = { Lining , Proportional } ,
            Ligatures = { CommonOff , TeX } ,
            WordSpace = { 1 , 0 , 0 } ,
            UprightFeatures = { RawFeature = { fallback=dbf#2 } } ,
            BoldFeatures = { RawFeature = { fallback=dbf#3 } }
          }
      }
    \cs_new_protected:Npn \dbf_serif_font:nn #1#2 { \setmainfont {#1} [#2] \setmathrm {#1} [#2] }
    \cs_new_protected:Npn \dbf_serif_heading_font:nn #1#2 { \renewfontfamily \dbfheadingfont {#1} [#2] }
    \NewCommandCopy \dbf_sans_heading_font: \dbfheadingfont
    \dbf_set_serif:Nnn \dbf_serif_font:nn { Regular } { SemiBold }
    \dbf_set_serif:Nnn \dbf_serif_heading_font:nn { Bold } { Bold }
  }

% Identifiers and code. Facit is 1.09 times as large as Inter where both look the same size.
\dbf_code_fonts:nnn { .917 } { .9 } { SemiBold }

% Formulas match the text: letters and figures come from its typeface, all other signs from a
% typeface for formulas. They start where the text of a list starts.
\cs_new_protected:Npn \dbf_math_fonts:nnnn #1#2#3#4 % formulas, text upright, text italic, options
  {
    \setmathfont {#1}
    \setmathfont {#2} [ range = { up/num , up/latin , up/Latin } , #4 ]
    \setmathfont {#3} [ range = { it/latin , it/Latin } , #4 ]
  }
\cs_generate_variant:Nn \dbf_math_fonts:nnnn { neee }
\bool_if:NTF \l_dbf_serif_bool
  {
    \dbf_math_fonts:neee { NewCMMath-Book.otf } { Literata-Regular } { Literata-Italic }
      { Path = \c_dbf_folder_tl literata/ , Extension = .ttf , Numbers = { Lining , Proportional } }
  }
  {
    \str_if_eq:VnTF \l_dbf_font_tl { facit }
      {
        \dbf_math_fonts:neee { NewCMSansMath-Regular.otf }
          { \l_dbf_facit_name_tl Regular } { \l_dbf_facit_name_tl Italic }
          {
            Path = \l_dbf_facit_folder_tl , Extension = .otf , Numbers = { Lining , Proportional } ,
            RawFeature = { +dbfl }
          }
      }
      {
        \dbf_math_fonts:neee { NewCMSansMath-Regular.otf } { Inter-Regular } { Inter-Italic }
          {
            Extension = .otf , RawFeature = { \c_dbf_inter_features_tl } ,
            Scale = \fp_eval:n { round ( 1 / \dbf_token:n { font.print-size-factor } , 4 ) }
          }
      }
  }
\AtBeginDocument { \setlength \mathindent { 1.4\l_dbf_base_dim } }

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 6  Page layout
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% One column with about 70 characters per line. In Facit that is 32 em: its letters are 0.456 em
% wide on average, those of Inter 0.494 em, for which the token text.measure.reading says 34 em.
% The wide margin on the outer side holds the numbers of headings and pages.
\dim_new:N \l_dbf_measure_dim
\dim_new:N \l_dbf_outer_dim
\dim_new:N \l_dbf_inner_dim
\bool_new:N \l_dbf_hang_bool   % numbers stand in the margin
\bool_set_true:N \l_dbf_hang_bool
% All numbers in the margin end at the same distance from the text.
\cs_new_protected:Npn \dbf_hang:n #1 { \llap { #1 \hskip \l_dbf_base_dim } }
\dim_set:Nn \l_dbf_page_width_dim { 210mm }
\dim_set:Nn \l_dbf_page_height_dim { 297mm }
\dim_set:Nn \l_dbf_top_dim { 33mm }
\str_case:VnF \l_dbf_edition_tl
  {
    { clear }
      {
        \dim_set:Nn \l_dbf_measure_dim { 158mm }
        \dim_set:Nn \l_dbf_outer_dim { 27mm }
        \bool_set_false:N \l_dbf_hang_bool
      }
    { large }
      {
        \dim_set:Nn \l_dbf_measure_dim { 160mm }
        \dim_set:Nn \l_dbf_outer_dim { 25mm }
        \bool_set_false:N \l_dbf_hang_bool
      }
    { easy }
      {
        \dim_set:Nn \l_dbf_measure_dim { 24\l_dbf_base_dim }
        \dim_set:Nn \l_dbf_outer_dim { 48mm }
      }
  }
  {
    \dim_set:Nn \l_dbf_measure_dim { 32\l_dbf_base_dim }
    \dim_set:Nn \l_dbf_outer_dim { 53mm }
  }
\dim_set:Nn \l_dbf_inner_dim { \l_dbf_page_width_dim - \l_dbf_outer_dim - \l_dbf_measure_dim }
\bool_if:NT \l_dbf_print_bool { \dim_set:Nn \l_dbf_bleed_dim { 3mm } }
% Areas and pictures at the edge of the page run into the bleed and 1 mm over the edge of the sheet,
% because many programs would show a white line there.
\dim_set:Nn \l_dbf_overrun_dim { \l_dbf_bleed_dim + 1mm }

\exp_args:Ne \geometry
  {
    paperwidth = \dim_eval:n { \l_dbf_page_width_dim + 2\l_dbf_bleed_dim } ,
    paperheight = \dim_eval:n { \l_dbf_page_height_dim + 2\l_dbf_bleed_dim } ,
    layoutwidth = \dim_use:N \l_dbf_page_width_dim ,
    layoutheight = \dim_use:N \l_dbf_page_height_dim ,
    layouthoffset = \dim_use:N \l_dbf_bleed_dim ,
    layoutvoffset = \dim_use:N \l_dbf_bleed_dim ,
    \bool_if:NTF \l_dbf_twoside_bool
      { inner = \dim_use:N \l_dbf_inner_dim } { left = \dim_use:N \l_dbf_outer_dim } ,
    textwidth = \dim_use:N \l_dbf_measure_dim ,
    top = \dim_use:N \l_dbf_top_dim ,
    textheight = \dim_eval:n
      {
        \l_dbf_line_dim * \int_div_truncate:nn { \dim_to_decimal_in_sp:n { 216mm - \l_dbf_base_dim } }
          { \dim_to_decimal_in_sp:n { \l_dbf_line_dim } }
        + \l_dbf_base_dim
      } ,
    headheight = \dim_eval:n { 1.5\l_dbf_base_dim } ,
    headsep = 10mm ,
    footskip = 15mm ,
    marginparwidth = 0pt , marginparsep = 0pt ,
  }
\setlength \topskip { \l_dbf_base_dim }
\raggedbottom
% Footnotes stand at the foot of the page, even if the text above them ends early.
\AssignSocketPlug { build/column/outputbox } { floats-space-footnotes }

% The print shop cuts at the trim box. These boxes stand in the entry of every single page: pages do
% not inherit them. LuaTeX rounds the size of the page to three decimals. The boxes are cut off there,
% because none of them may be larger than the page, not even by a hair.
\bool_if:NT \l_dbf_print_bool
  {
    \cs_new:Npn \dbf_box_entry:n #1 { ~ \fp_eval:n { trunc ( \dim_to_decimal_in_bp:n {#1} , 3 ) } }
    \pdfmanagement_add:nne { Page } { TrimBox }
      {
        [ \dbf_box_entry:n { \l_dbf_bleed_dim } \dbf_box_entry:n { \l_dbf_bleed_dim }
        \dbf_box_entry:n { \l_dbf_page_width_dim + \l_dbf_bleed_dim }
        \dbf_box_entry:n { \l_dbf_page_height_dim + \l_dbf_bleed_dim } ~ ]
      }
    \pdfmanagement_add:nne { Page } { BleedBox }
      {
        [ ~ 0 ~ 0 \dbf_box_entry:n { \l_dbf_page_width_dim + 2\l_dbf_bleed_dim }
        \dbf_box_entry:n { \l_dbf_page_height_dim + 2\l_dbf_bleed_dim } ~ ]
      }
  }

% Running head: the chapter. Foot: the page number in the margin, the title of the document beside
% it. Both are artifacts, so that screen readers do not repeat them on every page. PDF/UA wants to
% know in addition that they are a head and a foot.
\clist_map_inline:nn { header , footer }
  {
    \NewTaggingSocketPlug { build/page/#1 } { dbfdoc }
      { \tagpdfparaOff \dbf_artifact:nn { artifact = pagination/#1 } {##2} }
    \AssignTaggingSocketPlug { build/page/#1 } { dbfdoc }
  }
% They keep their size if a page ends within Leichte Sprache.
\dim_const:Nn \c_dbf_base_dim { \l_dbf_base_dim }
\dim_const:Nn \c_dbf_line_dim { \l_dbf_line_dim }
\AddToHook { build/page/reset } [ dbfdoc ]
  {
    \dim_set_eq:NN \l_dbf_base_dim \c_dbf_base_dim
    \dim_set_eq:NN \l_dbf_line_dim \c_dbf_line_dim
  }
% A title that is too long for its line ends after a word, with three dots.
\msg_new:nnnn { dbfdoc } { long-head }
  { The~title~"#1"~is~too~long~for~the~running~head. }
  { Give~the~chapter~a~short~title~as~well:~\token_to_str:N \chapter [short=\c_left_brace_str ...\c_right_brace_str] }
\msg_new:nnnn { dbfdoc } { long-foot }
  { The~title~"#1"~is~too~long~for~the~foot~of~the~pages. }
  {
    Give~the~document~a~short~title~as~well,~with~\token_to_str:N \documentinfo :~
    short-title=\c_left_brace_str ...\c_right_brace_str
  }
\seq_new:N \g_dbf_long_titles_seq   % those that the class has warned about
\cs_new_protected:Npn \dbf_running_text:nnn #1#2#3 % room, message, text
  {
    \normalfont \sffamily \small \color { dbf-text-muted }
    \dbf_repeated_title:
    \dbf_without_links:
    \hbox_set:Nn \l_tmpa_box {#3}
    \dim_compare:nNnT { \box_wd:N \l_tmpa_box } > {#1}
      {
        \protected@edef \l_tmpa_tl {#3}
        \dbf_plain_text:n { \l_tmpa_tl }
        \seq_if_in:NVF \g_dbf_long_titles_seq \l_dbf_plain_tl
          {
            \seq_gput_right:NV \g_dbf_long_titles_seq \l_dbf_plain_tl
            \msg_warning:nnV { dbfdoc } {#2} \l_dbf_plain_tl
          }
        \hbox_set:Nn \l_tmpb_box { \c_space_tl … }
        \lua_now:e
          {
            dbf.end_with_dots
              ( \int_eval:n { \l_tmpa_box } , \int_eval:n { \l_tmpb_box } , \dim_to_decimal_in_sp:n {#1} )
          }
      }
    \box_use_drop:N \l_tmpa_box
  }
\cs_new_protected:Npn \dbf_folio:
  { \normalfont \normalsize \sffamily \bfseries \color { dbf-text } \thepage }
\cs_new_protected:Npn \dbf_foot_text:
  {
    \hbox_set:Nn \l_tmpa_box { \bool_if:NF \l_dbf_hang_bool { \dbf_folio: \hskip 1em } }
    \exp_args:Ne \dbf_running_text:nnn { \dim_eval:n { \textwidth - \box_wd:N \l_tmpa_box } }
      { long-foot } { \l_dbf_foot_tl }
  }
\cs_new_protected:Npn \dbf_foot_left:
  {
    \bool_if:NTF \l_dbf_hang_bool
      { \dbf_hang:n { \dbf_folio: } } { \dbf_folio: \hskip 1em }
    \dbf_foot_text: \hfil
  }
\cs_new_protected:Npn \dbf_foot_right:
  {
    \hfil \dbf_foot_text:
    \bool_if:NTF \l_dbf_hang_bool
      { \rlap { \hskip \l_dbf_base_dim \dbf_folio: } } { \hskip 1em \dbf_folio: }
  }
\tl_new:N \l_dbf_foot_tl   % set by \documentinfo
\cs_new_protected:Npn \ps@dbfdoc
  {
    \cs_set_eq:NN \@mkboth \use_none:nn   % \chapter* sets the running head already
    \cs_set:Npn \chaptermark ##1 { \markboth {##1} {##1} }
    \cs_set:Npn \sectionmark ##1 { }
    \cs_set_nopar:Npn \@evenhead { \dbf_running_text:nnn { \textwidth } { long-head } { \leftmark } \hfil }
    \cs_set_nopar:Npn \@evenfoot { \dbf_foot_left: }
    \bool_if:NTF \l_dbf_twoside_bool
      {
        \cs_set_nopar:Npn \@oddhead { \hfil \dbf_running_text:nnn { \textwidth } { long-head } { \rightmark } }
        \cs_set_nopar:Npn \@oddfoot { \dbf_foot_right: }
      }
      {
        \cs_set_nopar:Npn \@oddhead { \dbf_running_text:nnn { \textwidth } { long-head } { \rightmark } \hfil }
        \cs_set_nopar:Npn \@oddfoot { \dbf_foot_left: }
      }
  }
% Pages on which a chapter starts have no running head: the title says the same.
\cs_new_protected:Npn \ps@dbfopening
  {
    \ps@dbfdoc
    \cs_set_eq:NN \@evenhead \prg_do_nothing:
    \cs_set_eq:NN \@oddhead \prg_do_nothing:
  }
\cs_set_eq:NN \ps@plain \ps@dbfopening
\cs_set_eq:NN \ps@headings \ps@dbfdoc
\pagestyle { dbfdoc }

% All pages are counted from the first one, in Arabic numerals. So the number on the page is the
% number that a PDF program needs to go there.
\RenewDocumentCommand \frontmatter { } { \clearpage \@mainmatterfalse }
\RenewDocumentCommand \mainmatter  { } { \clearpage \@mainmattertrue }
\RenewDocumentCommand \backmatter  { } { \clearpage \@mainmatterfalse }

% The page for a chapter or a title. An empty left page before it carries no head and foot.
\cs_new_protected:Npn \dbf_new_page:
  { \bool_if:NTF \l_dbf_openright_bool { \cleardoublepage } { \clearpage } }
\cs_set_protected:Npn \cleardoublepage
  {
    \clearpage
    \bool_if:NT \l_dbf_twoside_bool
      { \int_if_odd:nF { \c@page } { \thispagestyle { empty } \hbox { } \newpage } }
  }

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 7  Helpers
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Between two paragraphs there is half a line.
\cs_new:Npn \dbf_paragraph_skip: { .5\l_dbf_line_dim }
% Lines of small print have as many characters as those of the text, so they are shorter.
\cs_new_protected:Npn \dbf_short_lines:
  {
    \skip_add:Nn \rightskip
      {
        \dim_max:nn { 0pt }
          { \hsize - \fp_to_dim:n { \f@size * \dim_to_fp:n { \l_dbf_measure_dim } / \dim_to_fp:n { \l_dbf_base_dim } } }
      }
  }

% Hyphens only where they help: in words of at least seven letters, with at least three letters before
% the hyphen and four after it, not on two lines in a row, not in the last word of a paragraph, never
% at the foot of a page. Leichte Sprache has none at all.
\cs_set_nopar:Npn \ngermanhyphenmins { { 3 } { 4 } }
\cs_set_nopar:cpn { \g_dbf_english_tl hyphenmins } { { 3 } { 4 } }
\hyphenationmin = \str_if_eq:VnTF \l_dbf_edition_tl { easy } { 1000 } { 7 } \scan_stop:
\hyphenpenalty = 300 \scan_stop:
\exhyphenpenalty = 100 \scan_stop:
\doublehyphendemerits = 1000000 \scan_stop:
\finalhyphendemerits = 1000000 \scan_stop:
\tolerance = 3000 \scan_stop:
\emergencystretch = 2em \scan_stop:
\hbadness = 10000 \scan_stop:
\vbadness = 10000 \scan_stop:
% Long words that are frequent here divide where their parts meet: Behinderten-gleichstellungs-gesetz.
\babelhyphenation [ ngerman ]
  {
    barriere-frei ~ barriere-freie ~ barriere-freien ~ barriere-freier ~ barriere-freies ~ barriere-freiem ~
    Barriere-freiheit ~ Barriere-freiheits-stärkungs-gesetz ~ Barriere-freiheits-stärkungs-gesetzes ~
    Behinderten-gleichstellungs-gesetz ~ Behinderten-gleichstellungs-gesetzes ~
    Behinderten-rechts-konvention ~ schwer-behinderte ~ schwer-behinderten ~
    Informations-technik ~ Informations-verarbeitung ~ Kommunikations-technik ~
    Screen-reader ~ Screen-readern ~ Screen-readers ~ Braille-zeile ~ Braille-zeilen ~
    Alternativ-text ~ Alternativ-texte ~ Alternativ-texten ~ Mitglieder-versammlung ~
    Bildschirm-foto ~ Bildschirm-fotos ~ Seh-einschränkung ~ Seh-einschränkungen
  }
% No line of a paragraph stands alone at the head or the foot of a page.
\clubpenalty = 10000 \scan_stop:
\@clubpenalty = 10000 \scan_stop:
\widowpenalty = 10000 \scan_stop:
\displaywidowpenalty = 10000 \scan_stop:
\brokenpenalty = 10000 \scan_stop:
\predisplaypenalty = 10000 \scan_stop:

% Capitals for labels of up to three words, spaced. Screen readers and copied text get the normal
% spelling: the former find it in the structure, the latter in the content of the page. There is no
% capital ß in Facit, so words with ß stay as they are.
\cs_new_protected:Npn \dbf_caps:n #1
  {
    \str_if_in:nnTF {#1} { ß }
      { \dbf_caps_font: #1 }
      {
        \mode_leave_vertical:
        \tag_mc_end_push:
        \dbf_caps:ne {#1} { actualtext = { \text_purify:n {#1} } }
        \tag_mc_begin_pop:n { }
      }
  }
\cs_new_protected:Npn \dbf_caps:nn #1#2 % words, keys
  {
    \tag_struct_begin:n { tag = Span , #2 }
    \tag_mc_begin:n {#2}
    \dbf_caps_font: \text_uppercase:n {#1}
    \tag_mc_end:
    \tag_struct_end:
  }
\cs_generate_variant:Nn \dbf_caps:nn { ne }
\cs_new_protected:Npn \dbf_caps_font:
  {
    \bool_if:NTF \l_dbf_dark_bool
      { \addfontfeatures { LetterSpace = 9 , RawFeature = +case } }
      { \addfontfeatures { LetterSpace = 7 , RawFeature = +case } }
  }

% The left edge of the text on the current page.
\cs_new:Npn \dbf_text_left:
  {
    \bool_lazy_and:nnTF { \l_dbf_twoside_bool } { \int_if_odd_p:n { \c@page } }
      { \l_dbf_inner_dim } { \l_dbf_outer_dim }
  }

% A page that is laid out by hand, with \dbf_place:nnn.
\cs_new_protected:Npn \dbf_page:n #1
  {
    \nointerlineskip
    \vbox_to_ht:nn { \textheight } { \skip_zero:N \lineskip \skip_zero:N \parskip #1 \vss }
  }

% Material after this command starts exactly at the upper edge of the text area.
\cs_new_protected:Npn \dbf_page_top: { \vspace* { -\topskip } }

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 8  Headings
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% --- Documents without chapters

% Minutes, statutes and other short texts have sections only. The class notices this when the first
% heading of the text is a section: then the sections are the first level for screen readers, too,
% and count 1, 2, 3. The .aux file tells the next run, because a table of contents before the first
% section has to know it. A document that counts its sections in another way, such as the "§ 1" of
% statutes, keeps its own \thesection.
\bool_new:N \g_dbf_sections_bool        % the document has no chapters
\bool_new:N \g_dbf_first_heading_bool   % the first heading has been seen
\cs_new_eq:NN \dbf_number_in_chapter: \thesection
\cs_new_nopar:Npn \dbf_number_alone: { \@arabic \c@section }
\int_new:N \g_dbf_unnumbered_int   % see \dbf_inherit:NNn
\int_new:N \g_dbf_unlisted_int
\int_gset_eq:NN \g_dbf_unnumbered_int \c_max_int
\int_gset_eq:NN \g_dbf_unlisted_int \c_max_int
\msg_new:nnnn { dbfdoc } { chapter-after-section }
  { The~first~heading~is~a~section,~so~there~cannot~be~the~chapter~"#1". }
  { Begin~with~\token_to_str:N \chapter \c_space_tl or~\token_to_str:N \chapter *,~or~use~sections~only. }
\cs_new_protected:Npn \dbf_sections_only:
  {
    \bool_gset_true:N \g_dbf_sections_bool
    \int_gset_eq:NN \g_dbf_unnumbered_int \c_max_int
    \int_gset_eq:NN \g_dbf_unlisted_int \c_max_int
    \cs_if_eq:NNT \thesection \dbf_number_in_chapter: { \cs_gset_eq:NN \thesection \dbf_number_alone: }
  }
\cs_new_eq:NN \dbfdocsectionsonly \dbf_sections_only:   % the name in the .aux file
\cs_new_protected:Npn \dbf_first_section:
  {
    \bool_if:NF \g_dbf_first_heading_bool
      {
        \bool_gset_true:N \g_dbf_first_heading_bool
        \dbf_sections_only:
        \legacy_if:nT { @filesw } { \iow_now:Nn \@auxout { \dbfdocsectionsonly } }
      }
  }
\cs_new_protected:Npn \dbf_first_chapter:n #1
  {
    \bool_if:NTF \g_dbf_first_heading_bool
      { \bool_if:NT \g_dbf_sections_bool { \msg_error:nnn { dbfdoc } { chapter-after-section } {#1} } }
      {
        \bool_gset_true:N \g_dbf_first_heading_bool
        \bool_if:NT \g_dbf_sections_bool   % the document had no chapters in the last run
          {
            \bool_gset_false:N \g_dbf_sections_bool
            \cs_if_eq:NNT \thesection \dbf_number_alone: { \cs_gset_eq:NN \thesection \dbf_number_in_chapter: }
          }
      }
  }
% The level of a heading in the structure.
\cs_new:Npn \dbf_level:n #1 { \int_eval:n { #1 \bool_if:NT \g_dbf_sections_bool { - 1 } } }

% --- The structure of a heading

% Screen reader users jump from heading to heading; a level that is left out looks like a gap.
\int_new:N \g_dbf_last_level_int
\int_gset:Nn \g_dbf_last_level_int { -1 }
\msg_new:nnnn { dbfdoc } { heading-level }
  { The~heading~"#1"~leaves~out~a~level. }
  { After~a~chapter~comes~a~section,~then~a~subsection,~then~a~subsubsection. }
\cs_new_protected:Npn \dbf_check_level:nn #1#2
  {
    \int_compare:nNnT {#1} > { \g_dbf_last_level_int + 1 }
      { \msg_warning:nnn { dbfdoc } { heading-level } {#2} }
    \int_gset:Nn \g_dbf_last_level_int {#1}
  }

% A heading below one without a number has no number either, or it would continue that of another
% heading. In the same way, the contents leave out what stands below a heading that they leave out.
\cs_new_protected:Npn \dbf_inherit:NNn #1#2#3 % does this heading have it?, last level without it, level
  {
    \int_compare:nNnTF {#3} > #2
      { \bool_set_false:N #1 }
      { \int_gset:Nn #2 { \bool_if:NTF #1 { \c_max_int } {#3} } }
  }

% The layout, the last argument, draws number and title with the functions below. It may put them
% anywhere; in the structure they stand together.
\bool_new:N \l_dbf_starred_in_contents_bool   % the contents list this heading although it has a star
\bool_new:N \l_dbf_in_contents_bool
\bool_new:N \g_dbf_appendix_bool
\bool_new:N \l_dbf_numbered_bool
\tl_new:N \l_dbf_title_tl
\cs_new_protected:Npn \dbf_heading:nnnnnn #1#2#3#4#5#6 % name, level, star, short, title, layout
  {
    \legacy_if:nT { @noskipsec } { \leavevmode }
    \par
    \bool_set:Nn \l_dbf_numbered_bool
      {
        \bool_lazy_all_p:n
          {
            { \bool_not_p:n {#3} }
            { \int_compare_p:nNn {#2} < { \c@secnumdepth + 1 } }
            { \legacy_if_p:n { @mainmatter } }
          }
      }
    \dbf_inherit:NNn \l_dbf_numbered_bool \g_dbf_unnumbered_int {#2}
    \bool_set:Nn \l_dbf_in_contents_bool { \l_dbf_starred_in_contents_bool || ! #3 }
    \dbf_inherit:NNn \l_dbf_in_contents_bool \g_dbf_unlisted_int {#2}
    \exp_args:Ne \dbf_heading_begin:nn { \dbf_level:n {#2} } {#5}
    \group_begin:
      \tagpdfparaOff
      \tl_set:Nn \l_dbf_title_tl {#5}
      \bool_if:NT \l_dbf_numbered_bool { \stepcounter {#1} }
      #6
      \par
    \group_end:
    \UseTaggingSocket { sec/title/end }
    \tl_gset_eq:NN \@currentHref \g_dbf_heading_href_tl
    \dbf_label_title:n {#5}
    \bool_if:NT \l_dbf_numbered_bool
      {
        \tl_set:Ne \@currentlabel { \use:c { p@#1 } \use:c { the#1 } }
        \tl_set:Nn \@currentcounter {#1}
      }
    \bool_if:NTF \l_dbf_in_contents_bool
      {
        \addcontentsline { toc } {#1}
          { \bool_if:NT \l_dbf_numbered_bool { \protect \numberline { \use:c { the#1 } } } #4 }
      }
      { \dbf_bookmark:nnn {#1} {#2} {#4} }
    \use:c { #1mark } {#4}
  }
% What a \label after the heading stands for. A heading without a number is quoted: section "Thanks".
% Quotation marks within the title become single ones.
\cs_new_protected:Npn \dbf_label_title:n #1
  {
    \tl_set:Nn \@currentlabelname {#1}
    \dbf_one_line:N \@currentlabelname
    \tl_set_eq:NN \l_tmpa_tl \@currentlabelname
    \tl_map_inline:nn { { „ ‚ } { “ ‘ } { ” ’ } } { \tl_replace_all:Nnn \l_tmpa_tl ##1 }
    \tl_set:Ne \@currentlabel { \exp_not:N \dbfdocquoted { \exp_not:V \l_tmpa_tl } }
  }
\cs_new_protected:Npn \dbfdocquoted #1 { \dbf_quoted:n {#1} }   % the name in the .aux file
\cs_new:Npn \dbf_quoted:n #1 { \dbfdocopeningquotename #1 \dbfdocclosingquotename }
% Headings that are not in the contents, such as that of the contents themselves, get a bookmark.
\cs_new_protected:Npn \dbf_bookmark:nnn #1#2#3 % name, level, title
  {
    \int_compare:nNnF {#2} > { \c@tocdepth }
      { \use:e { \exp_not:N \bookmark [ level = #1 , dest = \@currentHref ] } {#3} }
  }
\cs_new_protected:Npn \dbf_heading_begin:nn #1#2 % level in the structure, title
  {
    \dbf_check_level:nn {#1} {#2}
    \UseTaggingSocket { sec/end } {#1}
    \UseTaggingSocket { sec/begin } { {#1} { tag = \UseStructureName { sec/#1 } } }
    \UseTaggingSocket { sec/title/begin } { {#1} {#2} }
  }
% \autoref takes its word from the name of the target. A footnote in the title makes a target, too, but
% the contents lead to the heading.
\tl_new:N \g_dbf_heading_href_tl
\cs_new_protected:Npn \dbf_heading_target:n #1
  {
    \bool_if:NTF \l_dbf_numbered_bool
      { \bool_if:NTF \g_dbf_appendix_bool { \MakeLinkTarget [ appendix ] {#1} } { \MakeLinkTarget {#1} } }
      { \MakeLinkTarget [#1] { } }
    \tl_gset_eq:NN \g_dbf_heading_href_tl \@currentHref
  }
\cs_new_protected:Npn \dbf_heading_number:nnn #1#2#3 % level, keys of the structure, material
  {
    \tag_struct_begin:n { tag = \UseStructureName { sec/ \dbf_level:n {#1} /number } , #2 }
    \tag_mc_begin:n {#2}
    #3
    \tag_mc_end:
    \tag_struct_end:
  }
\cs_generate_variant:Nn \dbf_heading_number:nnn { nen }

% The title in balanced lines.
\cs_new_protected:Npn \dbf_heading_title:nn #1#2 % name, width
  {
    \dbf_balance:eV {#2} \l_dbf_title_tl
    \dbf_heading_paragraph:n { \linewidth - \l_dbf_balanced_dim }
    \noindent
    \dbf_heading_target:n {#1}
    \dbf_mc:n { \l_dbf_title_tl }
    \par
  }

% A heading in the text: its number stands in the margin, or before the title where the margin is
% too narrow for it.
\dim_new:N \l_dbf_number_dim
\cs_new_protected:Npn \dbf_heading_line:nnnn #1#2#3#4 % name, level, font, number
  {
    #3
    \bool_lazy_and:nnTF { \l_dbf_numbered_bool } { \bool_not_p:n { \l_dbf_hang_bool } }
      { \settowidth \l_dbf_number_dim { #4 \hskip .6em } } { \dim_zero:N \l_dbf_number_dim }
    \dbf_balance:eV { \dim_eval:n { \linewidth - \l_dbf_number_dim } } \l_dbf_title_tl
    \dbf_heading_paragraph:n { \linewidth - \l_dbf_number_dim - \l_dbf_balanced_dim }
    \dim_set_eq:NN \l_dbf_first_height_dim \topskip
    \dim_set_eq:NN \hangindent \l_dbf_number_dim
    \hangafter = 1 \scan_stop:
    \noindent
    \dbf_heading_target:n {#1}
    \bool_if:NT \l_dbf_numbered_bool
      {
        \bool_if:NTF \l_dbf_hang_bool
          { \dbf_heading_number:nnn {#2} { } { \dbf_hang:n {#4} } }
          { \dbf_heading_number:nnn {#2} { } { \hbox_to_wd:nn { \l_dbf_number_dim } { #4 \hfil } } }
      }
    \dbf_mc:n { \l_dbf_title_tl }
    \par
  }

% --- Sections

% The space above a heading is larger than the space below it, so that it belongs to its text.
% Directly after another heading the space above shrinks, but not after the introduction of a chapter.
\bool_new:N \g_dbf_after_lead_bool   % nothing has followed the introduction yet
\tl_new:N \l_dbf_short_tl
\keys_define:nn { dbfdoc / section } { short .tl_set:N = \l_dbf_short_tl }
\cs_new_protected:Npn \dbf_section:nnnnnnn #1#2#3#4#5#6#7 % name, level, star, keys, title, font, above
  {
    \par
    \tl_clear:N \l_dbf_short_tl
    \keys_set:nn { dbfdoc / section } {#4}
    \tl_if_empty:NT \l_dbf_short_tl { \tl_set:Nn \l_dbf_short_tl {#5} }
    \dbf_one_line:N \l_dbf_short_tl
    \legacy_if:nTF { @nobreak }
      {
        \everypar { }
        \bool_if:NTF \g_dbf_after_lead_bool
          { \addvspace { #7\l_dbf_line_dim } } { \vskip .5\l_dbf_line_dim }
      }
      { \addpenalty { -300 } \addvspace { #7\l_dbf_line_dim } }
    \bool_gset_false:N \g_dbf_after_lead_bool
    \dbf_heading:nnnVnn {#1} {#2} {#3} \l_dbf_short_tl {#5}
      { \dbf_heading_line:nnnn {#1} {#2} {#6} { \use:c { the#1 } } }
    % The space below is the space between two paragraphs.
    \nobreak
    \@afterindentfalse
    \@afterheading
  }
\cs_generate_variant:Nn \dbf_heading:nnnnnn { nnnV }
\cs_new_protected:Npn \dbf_section_font:n #1
  { \dbfheadingfont \color { dbf-heading } \dbf_size:n {#1} }
\RenewDocumentCommand \section { s ={short}O{} m }
  { \dbf_first_section: \dbf_main_section:nnn {#1} {#2} {#3} }
\cs_new_protected:Npn \dbf_main_section:nnn #1#2#3 % star, keys, title
  {
    \dbf_place_floats:
    \dbf_section:nnnnnnn { section } { 1 } {#1} {#2} {#3} { \dbf_section_font:n { h3 } } { 2 }
  }
% In larger type a page has fewer lines, and a picture or table that finds no room waits longer. So
% that it does not turn up in the middle of another subject, it is placed before the next section.
\cs_new_protected:Npn \dbf_place_floats:
  {
    \str_if_eq:VnF \l_dbf_edition_tl { normal }
      {
        \par
        \tl_if_empty:NF \@deferlist
          { \newpage \tl_if_empty:NF \@deferlist { \clearpage } }
      }
  }
\RenewDocumentCommand \subsection { s ={short}O{} m }
  {
    \dbf_section:nnnnnnn { subsection } { 2 } {#1} {#2} {#3}
      { \normalfont \bfseries \color { dbf-heading } \dbf_size:ee { \dbf_token:n { ratio.lead } } { 1.2 } } { 1.5 }
  }
\RenewDocumentCommand \subsubsection { s ={short}O{} m }
  {
    \dbf_section:nnnnnnn { subsubsection } { 3 } {#1} {#2} {#3}
      { \normalfont \normalsize \bfseries \color { dbf-heading } } { 1.5 }
    \vskip -\parskip   % as large as the text, it stands directly above its paragraph
  }
% Headings that start a paragraph.
\RenewDocumentCommand \paragraph { s O{#3} m }
  {
    \dbf_run_in:nnnnnn { paragraph } { 4 } { \l_dbf_line_dim }
      { \normalfont \normalsize \bfseries \color { dbf-heading } } {#3} {#2}
  }
\RenewDocumentCommand \subparagraph { s O{#3} m }
  {
    \dbf_run_in:nnnnnn { subparagraph } { 5 } { .5\l_dbf_line_dim }
      { \normalfont \normalsize \bfseries } {#3} {#2}
  }
% LaTeX sets the title when the text begins, with the code in \@svsechd. A \label comes earlier; so
% the name of the target is fixed here.
\int_new:N \g_dbf_run_in_int
\cs_new_protected:Npn \dbf_run_in:nnnnnn #1#2#3#4#5#6 % name, level, space above, font, title, short
  {
    \exp_args:Ne \dbf_check_level:nn { \dbf_level:n {#2} } {#5}
    \use:e { \exp_not:n { \@startsection {#1} } { \dbf_level:n {#2} } }
      { \z@ } {#3} { -.6em } {#4} [#6] {#5}
    \dbf_label_title:n {#5}
    \int_gincr:N \g_dbf_run_in_int
    \tl_gset:Ne \@currentHref { #1.run-in. \int_use:N \g_dbf_run_in_int }
    \tl_put_right:Ne \@svsechd { \exp_not:n { \MakeLinkTarget * } { \@currentHref } }
  }
\setcounter { secnumdepth } { 2 }
\setcounter { tocdepth } { 1 }

% Long documents are divided into chapters; the design system has no design for parts.
\msg_new:nnn { dbfdoc } { part }
  { This~class~has~no~parts.~Divide~the~document~with~\token_to_str:N \chapter . }

% --- Chapters

\tl_new:N \l_dbf_lead_tl
\tl_new:N \l_dbf_picture_tl
\tl_new:N \l_dbf_alt_tl
\tl_new:N \l_dbf_credit_tl
\keys_define:nn { dbfdoc / opening }
  {
    style .choices:nn = { plain , ring , band , navy , picture }
      { \tl_set_eq:NN \l_dbf_chapter_style_tl \l_keys_choice_tl } ,
    short .tl_set:N = \l_dbf_short_tl ,
    lead .tl_set:N = \l_dbf_lead_tl ,
    picture .tl_set:N = \l_dbf_picture_tl ,
    alt .tl_set:N = \l_dbf_alt_tl ,
    credit .tl_set:N = \l_dbf_credit_tl ,
  }
\msg_new:nnnn { dbfdoc } { chapter-picture }
  { The~chapter~"#1"~needs~a~picture~and~its~alternative~text. }
  { Give~both:~\token_to_str:N \chapter [style=picture,~picture=file,~alt=\c_left_brace_str ...\c_right_brace_str ]... }

\AddToHook { cmd/appendix/after }
  {
    \bool_gset_true:N \g_dbf_appendix_bool
    \bool_if:NT \g_dbf_sections_bool { \cs_gset_nopar:Npn \thesection { \@Alph \c@section } }
  }

% The LaTeX of 2025 defines \chapter and \part anew after every class. These definitions have to come
% later still.
\DeclareHookRule { class/after } { dbfdoc/chapter } { after } { latex-lab-testphase-sec }
\AddToHook { class/after } [ dbfdoc/chapter ]
  {
    \RenewDocumentCommand \chapter { s ={short}O{} m }
      {
        \bool_lazy_and:nnTF {#1} { \g_dbf_first_heading_bool && \g_dbf_sections_bool }
          { \dbf_main_section:nnn {#1} { } {#3} }   % such as the sources of a text without chapters
          { \dbf_first_chapter:n {#3} \dbf_chapter:nnn {#1} {#2} {#3} }
      }
    \RenewDocumentCommand \part { s O{} m } { \msg_error:nn { dbfdoc } { part } }
  }
\exp_args_generate:n { nnno }
\bool_new:N \l_dbf_same_page_bool   % set by \listoftables
\bool_new:N \g_dbf_after_figures_bool
\cs_new_protected:Npn \dbf_chapter:nnn #1#2#3 % star, keys, title
  {
    \bool_if:NTF \l_dbf_same_page_bool { \par \vskip 2\l_dbf_line_dim } { \dbf_new_page: }
    \bool_gset_false:N \g_dbf_after_figures_bool
    \tl_set_eq:NN \l_dbf_chapter_style_tl \l_dbf_chapter_default_tl
    \tl_clear:N \l_dbf_short_tl
    \tl_clear:N \l_dbf_lead_tl
    \tl_clear:N \l_dbf_picture_tl
    \tl_clear:N \l_dbf_alt_tl
    \tl_clear:N \l_dbf_credit_tl
    \keys_set:nn { dbfdoc / opening } {#2}
    \tl_if_empty:NT \l_dbf_short_tl { \tl_set:Nn \l_dbf_short_tl {#3} }
    \dbf_one_line:N \l_dbf_short_tl
    % The ring counts chapters; without a number, or with the letter of an appendix, it would show
    % nothing.
    \bool_lazy_and:nnT
      { \str_if_eq_p:Vn \l_dbf_chapter_style_tl { ring } }
      {
        \bool_lazy_any_p:n
          { {#1} { \bool_not_p:n { \legacy_if_p:n { @mainmatter } } } { \g_dbf_appendix_bool } }
      }
      { \tl_set:Nn \l_dbf_chapter_style_tl { plain } }
    \bool_lazy_and:nnT
      { \str_if_eq_p:Vn \l_dbf_chapter_style_tl { picture } }
      { \bool_lazy_or_p:nn { \tl_if_empty_p:N \l_dbf_picture_tl } { \tl_if_empty_p:N \l_dbf_alt_tl } }
      {
        \msg_error:nnn { dbfdoc } { chapter-picture } {#3}
        \tl_set:Nn \l_dbf_chapter_style_tl { plain }
      }
    \thispagestyle { dbfopening }
    \global \@topnum \z@   % no floating picture above the title
    \exp_args:Nnnno \use:c { dbf_chapter_ \l_dbf_chapter_style_tl :nnn } {#1} {#3} { \l_dbf_short_tl }
    \bool_gset:Nn \g_dbf_after_lead_bool { \bool_not_p:n { \tl_if_empty_p:N \l_dbf_lead_tl } }
    \@afterindentfalse
    \@afterheading
  }

% The space between an opening and the text. If the first block of the text does not fit on the
% page, the page ends here. Without this place TeX would leave an empty page before the opening.
\cs_new_protected:Npn \dbf_opening_end:n #1 { \penalty 9999 \vskip \dim_eval:n {#1} \scan_stop: }

% The first lines of a chapter in a larger size; `lead` is also an environment for the text.
\cs_new_protected:Npn \dbf_lead_font:
  { \normalfont \dbf_size:n { lead } \hyphenpenalty = 10000 \exhyphenpenalty = 10000 \scan_stop: }
\cs_new_protected:Npn \dbf_opening_lead:n #1 % colour
  {
    \tl_if_empty:NF \l_dbf_lead_tl
      {
        \group_begin:
          \dbf_lead_font: \dbf_light_type: \color {#1}
          \l_dbf_lead_tl \par
        \group_end:
      }
  }

% "KAPITEL 3" with the stripe of the kicker in front.
\cs_new_protected:Npn \dbf_kicker_font: { \normalfont \small \sffamily \bfseries }
\cs_new_protected:Npn \dbf_kicker_stripe:n #1 % colour
  {
    \dbf_artifact:n
      {
        \hbox_to_wd:nn { 2.4444\l_dbf_base_dim }
          {
            \color {#1}
            \raisebox { .08em } { \dbf_stripe:nn { 1.7778\l_dbf_base_dim } { .55em } }
            \hss
          }
      }
  }
\cs_new_protected:Npn \dbf_chapter_kicker:nn #1#2 % colour of the stripe, colour of the words
  {
    \bool_if:NT \l_dbf_numbered_bool
      {
        \group_begin:
          \dbf_kicker_font: \dbf_light_type: \color {#2}
          \noindent
          \dbf_kicker_stripe:n {#1}
          \dbf_heading_number:nen { 0 } { actualtext = { \@chapapp \c_space_tl \thechapter \c_space_tl } }
            { \dbf_caps_font: \text_uppercase:n { \@chapapp } ~ \thechapter }
          \par
        \group_end:
        \nobreak
        \vskip .6\l_dbf_line_dim
      }
  }

% The space between the title and the introduction, from the last line of letters of the one to the
% top of the other: the same in all openings.
\cs_new:Npn \dbf_title_gap: { 1.6\l_dbf_line_dim }

% Every opener that is laid out by hand first builds its boxes in the order for screen readers and
% then puts them in their places.
\box_new:N \g_dbf_heading_box
\box_new:N \g_dbf_lead_box
\box_new:N \g_dbf_picture_box
\dim_new:N \g_dbf_area_dim
\cs_new_protected:Npn \dbf_opening:nnnnnnn #1#2#3#4#5#6#7 % star, title, short, width, colours of stripe, title, text
  {
    \dbf_heading:nnnnnn { chapter } { 0 } {#1} {#3} {#2}
      {
        \vbox_gset:Nn \g_dbf_heading_box
          {
            \dbf_box_paragraphs:n {#4}
            \dbf_chapter_kicker:nn {#5} {#7}
            \dbfheadingfont \color {#6}
            \dbf_fit:nnnnV { h1 , h1-small , h2 } { \dbf_token:n { text.line-height.heading } }
              { \hsize } { 4 } \l_dbf_title_tl
            \dbf_heading_title:nn { chapter } { \hsize }
          }
        % The space below counts from the last line of letters, with or without descenders.
        \box_gset_dp:Nn \g_dbf_heading_box { 0pt }
      }
    \tl_if_empty:NTF \l_dbf_lead_tl
      { \vbox_gset:Nn \g_dbf_lead_box { } }
      {
        \vbox_gset:Nn \g_dbf_lead_box
          {
            \dbf_box_paragraphs:n { \dim_min:nn {#4} { 24\l_dbf_base_dim * 11 / 9 } }
            \dbf_opening_lead:n {#7}
          }
      }
  }
\cs_new:Npn \dbf_total_height:N #1 { \box_ht_plus_dp:N #1 }

% Who made a large picture, in small print below it. The box begins at the edge of the picture; the
% distance is that of a caption.
\box_new:N \g_dbf_credit_box
\cs_new_protected:Npn \dbf_credit:nN #1#2 % width, text
  {
    \vbox_gset:Nn \g_dbf_credit_box
      {
        \tl_if_empty:NF #2
          { \dbf_box_paragraphs:n {#1} \hbox { } \small \color { dbf-text-muted } #2 \par }
      }
  }
% Its height decides how high the picture can be, but in the structure it comes after the picture.
\cs_new_protected:Npn \dbf_credit_measure:nN #1#2
  {
    \SuspendTagging { \dbf_credit_measure:nN }
    \dbf_credit:nN {#1} #2
    \ResumeTagging { \dbf_credit_measure:nN }
  }

% plain: at the head of a page, the number in the margin.
\cs_new_protected:Npn \dbf_chapter_plain:nnn #1#2#3
  {
    \vspace* { \l_dbf_line_dim }
    \dbf_heading:nnnnnn { chapter } { 0 } {#1} {#3} {#2}
      { \dbf_heading_line:nnnn { chapter } { 0 } { \dbf_section_font:n { h2 } } { \thechapter } }
    \nobreak
    \vskip .25\l_dbf_line_dim
    \dbf_opening_lead:n { dbf-text }
    \dbf_opening_end:n { .75\l_dbf_line_dim }
  }

% ring: the number in the outer ring of the logo. One of its nine segments is dark, and chapter by
% chapter it moves on clockwise, beginning at the opening of the ring on the right.
\cs_new_protected:Npn \dbf_chapter_ring:nnn #1#2#3
  {
    \dbf_page_top:
    \dbf_heading:nnnnnn { chapter } { 0 } {#1} {#3} {#2}
      {
        \dim_set:Nn \l_tmpa_dim { \dim_min:nn { 12.5\l_dbf_base_dim } { 50mm } }
        \noindent
        \dbf_ring:nn { \l_tmpa_dim }   % its files count the other way
          {
            \int_compare:nNnTF \l_dbf_segment_int = { 9 - \int_mod:nn { \c@chapter - 1 } { 9 } }
              { dbf-ornament } { dbf-blue-100 }
          }
        \dbf_heading_number:nen { 0 } { actualtext = { \@chapapp \c_space_tl \thechapter \c_space_tl } }
          {
            \vbox_to_ht:nn { \l_tmpa_dim }
              {
                \vss
                \hbox_to_wd:nn { \l_tmpa_dim }
                  { \hss \dbfheadingfont \color { dbf-heading } \dbf_size:n { h1 } \thechapter \hss }
                \vss
              }
          }
        \par
        \nobreak
        \vskip 2\l_dbf_line_dim
        \dbfheadingfont \color { dbf-heading }
        \dbf_fit:nnnnV { h1 , h1-small , h2 } { \dbf_token:n { text.line-height.heading } }
          { \linewidth } { 4 } \l_dbf_title_tl
        \dbf_heading_title:nn { chapter } { \linewidth }
      }
    \nobreak
    \vskip .5\l_dbf_line_dim
    \dbf_opening_lead:n { dbf-text }
    \dbf_opening_end:n { \l_dbf_line_dim }
  }

% band: a pale band across the page that ends below the lead.
\cs_new_protected:Npn \dbf_chapter_band:nnn #1#2#3
  {
    \dbf_opening:nnnnnnn {#1} {#2} {#3} { \linewidth } { dbf-ornament } { dbf-heading } { dbf-text }
    \dim_gset:Nn \g_dbf_area_dim
      {
        \l_dbf_top_dim + \dbf_total_height:N \g_dbf_heading_box + 2.5\l_dbf_line_dim
        + \box_if_empty:NTF \g_dbf_lead_box { .25\l_dbf_line_dim }
          { \dbf_title_gap: + \dbf_total_height:N \g_dbf_lead_box }
      }
    \dbf_background:n
      { \dbf_area:nnnnn { dbf-surface-calm } { 0pt } { 0pt } { \l_dbf_page_width_dim } { \g_dbf_area_dim } }
    \dbf_page_top:
    \nointerlineskip
    \box_use_drop:N \g_dbf_heading_box
    \nobreak
    \vskip \dbf_title_gap: \scan_stop:
    \nointerlineskip
    \box_use_drop:N \g_dbf_lead_box
    \dbf_opening_end:n { 3.5\l_dbf_line_dim }
  }

% navy: a page of its own with an arc of the ring; the text starts on the next page.
\cs_new_protected:Npn \dbf_navy_page:
  {
    \dbf_background:n
      {
        \dbf_area:nnnnn { dbf-surface-emphasis } { 0pt } { 0pt } { \l_dbf_page_width_dim } { \l_dbf_page_height_dim }
        \color { dbf-emphasis-ring }
        \dbf_background_picture:nnnn { 98mm } { -72mm } { width = 252mm } { motifs/ring-outer }
      }
  }
\cs_new_protected:Npn \dbf_chapter_navy:nnn #1#2#3
  {
    \thispagestyle { empty }
    \bool_set_true:N \l_dbf_dark_bool
    \dbf_opening:nnnnnnn {#1} {#2} {#3} { 156mm }
      { dbf-emphasis-ornament } { dbf-emphasis-text } { dbf-emphasis-text }
    \bool_set_false:N \l_dbf_dark_bool
    \dbf_navy_page:
    \dbf_page:n
      {
        \dim_set:Nn \l_tmpa_dim
          { 262mm - \dbf_total_height:N \g_dbf_heading_box - \dbf_total_height:N \g_dbf_lead_box - \dbf_title_gap: }
        \dbf_place:nnn { 27mm } { \l_tmpa_dim } { \box_use:N \g_dbf_heading_box }
        \dbf_place:nnn { 27mm } { \l_tmpa_dim + \dbf_total_height:N \g_dbf_heading_box + \dbf_title_gap: }
          { \box_use:N \g_dbf_lead_box }
      }
    \clearpage
  }

% picture: a picture across the upper part of the page. In the structure it follows the title. If a long
% title needs more room, the picture gets lower.
\dim_new:N \l_dbf_picture_end_dim
\dim_new:N \l_dbf_picture_height_dim
\dim_set:Nn \l_dbf_picture_height_dim
  { \dim_compare:nNnTF \l_dbf_base_dim > { 15bp } { 100mm } { 128mm } }
\cs_new_protected:Npn \dbf_chapter_picture:nnn #1#2#3
  {
    \dbf_opening:nnnnnnn {#1} {#2} {#3} { \linewidth } { dbf-ornament } { dbf-heading } { dbf-text }
    \dbf_credit_measure:nN { \linewidth } \l_dbf_credit_tl
    \dim_set:Nn \l_dbf_picture_end_dim
      {
        \l_dbf_top_dim + \textheight - \dbf_total_height:N \g_dbf_credit_box - 13mm - \l_dbf_line_dim
        - \dbf_total_height:N \g_dbf_heading_box - \dbf_title_gap: - \dbf_total_height:N \g_dbf_lead_box
      }
    \dim_set:Nn \l_dbf_picture_end_dim
      { \dim_max:nn { 60mm } { \dim_min:nn \l_dbf_picture_height_dim \l_dbf_picture_end_dim } }
    \hbox_gset:Nn \g_dbf_picture_box
      {
        \dbf_cover_picture:nnVV
          { \l_dbf_page_width_dim + 2\l_dbf_overrun_dim } { \l_dbf_picture_end_dim + \l_dbf_overrun_dim }
          \l_dbf_alt_tl \l_dbf_picture_tl
      }
    \dbf_credit:nN { \linewidth } \l_dbf_credit_tl
    \dbf_page_top:
    \dbf_place:nnn { -\l_dbf_overrun_dim } { -\l_dbf_overrun_dim } { \box_use_drop:N \g_dbf_picture_box }
    \dbf_place:nnn { \dbf_text_left: } { \l_dbf_picture_end_dim } { \box_use:N \g_dbf_credit_box }
    \nobreak
    \vskip \dim_eval:n
      { \l_dbf_picture_end_dim + \dbf_total_height:N \g_dbf_credit_box + 13mm - \l_dbf_top_dim }
    \nointerlineskip
    \box_use_drop:N \g_dbf_heading_box
    \nobreak
    \vskip \dbf_title_gap: \scan_stop:
    \nointerlineskip
    \box_use_drop:N \g_dbf_lead_box
    \dbf_opening_end:n { \l_dbf_line_dim }
  }

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 9  Contents
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Numbers stand in the margin as at the headings themselves. The page number follows its entry
% directly: across a wide gap or a row of dots, people who enlarge the page lose the line. All entries
% are links, but everybody knows that, so they look like text: only links among words are underlined.
\RenewDocumentCommand \tableofcontents { }
  { \dbf_contents:nn { toc } { \contentsname } }
\RenewDocumentCommand \listoffigures { }
  {
    \dbf_contents:nn { lof } { \listfigurename }
    \par
    \bool_gset_true:N \g_dbf_after_figures_bool
  }
% Two short lists share a page: the list of tables stays below the list of figures if half of the
% page is still free.
\RenewDocumentCommand \listoftables { }
  {
    \group_begin:
      \bool_lazy_and:nnT
        { \g_dbf_after_figures_bool } { \dim_compare_p:nNn { \pagetotal } < { .5\textheight } }
        { \bool_set_true:N \l_dbf_same_page_bool }
      \dbf_contents:nn { lot } { \listtablename }
    \group_end:
  }
% The contents also list the sources and the lists of figures and tables: people look for them there.
% The numbers of the sources stand in the margin like all others.
\AddToHook { env/thebibliography/begin } [ dbfdoc ]
  {
    \bool_set_true:N \l_dbf_starred_in_contents_bool
    \str_if_eq:VnT \l_dbf_chapter_default_tl { picture } { \tl_set:Nn \l_dbf_chapter_default_tl { plain } }
  }
\cs_set_protected:Npn \@openbib@code
  {
    \bool_if:NT \l_dbf_hang_bool
      {
        \dim_zero:N \leftmargin
        \dim_set_eq:NN \labelsep \l_dbf_base_dim
      }
  }
\cs_new_protected:Npn \dbf_contents:nn #1#2 % kind of the list, title
  {
    \bool_set:Nn \l_dbf_starred_in_contents_bool { ! \str_if_eq_p:nn {#1} { toc } }
    \bool_if:NTF \g_dbf_sections_bool
      { \dbf_main_section:nnn { \BooleanTrue } { } {#2} \vskip .5\l_dbf_line_dim }
      { \dbf_chapter:nnn { \BooleanTrue } { style = plain } {#2} }
    \bool_set_false:N \l_dbf_starred_in_contents_bool
    \group_begin:
      \bool_set_false:N \l_dbf_underline_bool
      \everypar { }
      \@starttoc {#1}
    \group_end:
  }

\cs_new_protected:Npn \dbf_contents_entry:nnnnn #1#2#3#4#5 % level, space above, font, text, page
  {
    \int_compare:nNnF {#1} > { \c@tocdepth }
      {
        \par
        % The best place for a page break is before a chapter, but not before the first one. The
        % page may end early there: only with stretching space does TeX take this penalty into
        % account.
        \legacy_if:nTF { @nobreak }
          { \legacy_if_gset_false:n { @nobreak } }
          {
            \int_compare:nNnT {#1} = { 0 }
              { \vskip 0pt plus 1fil \penalty -300 \vskip 0pt plus -1fil \scan_stop: }
          }
        \addvspace {#2}
        \group_begin:
          \skip_zero:N \parskip
          \hyphenpenalty = 10000 \scan_stop:
          \interlinepenalty = 10000 \scan_stop:
          \cs_set_eq:NN \numberline \dbf_contents_number:n
          \dbf_repeated_title:
          \bool_if:NF \l_dbf_hang_bool
            { \leftskip = 2.5\l_dbf_base_dim \parindent = -2.5\l_dbf_base_dim \scan_stop: }
          #3
          \leavevmode
          \tl_set:Nn \l_dbf_link_text_tl {#4}
          \UseHookWithArguments { contentsline/text/before } { 4 } {#1} {#4} {#5} { \@contentsline@destination }
          { \dbf_without_links: \use:c { contentsline@text@#1@format } {#4} }
          \UseHookWithArguments { contentsline/text/after } { 4 } {#1} {#4} {#5} { \@contentsline@destination }
          \nobreak
          \hskip 1em
          \UseHookWithArguments { contentsline/page/before } { 4 } {#1} {#4} {#5} { \@contentsline@destination }
          { \normalfont \normalsize \dbf_contents_color:n { dbf-text-muted } \dbf_equal_figures: #5 }
          \UseHookWithArguments { contentsline/page/after } { 4 } {#1} {#4} {#5} { \@contentsline@destination }
          \par
        \group_end:
      }
  }
\cs_new_protected:Npn \dbf_contents_color:n #1 { \color {#1} \hypersetup { linkcolor = #1 } }
\cs_new_protected:Npn \dbf_contents_number:n #1
  {
    \bool_if:NTF \l_dbf_hang_bool
      { \dbf_hang:n { \dbf_contents_number_tagged:n {#1} } }
      { \hbox_to_wd:nn { 2.5\l_dbf_base_dim } { \dbf_contents_number_tagged:n {#1} \hfil } }
  }
\cs_new_protected:Npn \dbf_contents_number_tagged:n #1
  {
    \UseHookWithArguments { contentsline/number/before } { 1 } {#1}
    #1
    \UseHookWithArguments { contentsline/number/after } { 1 } {#1}
  }
\cs_set_protected:Npn \l@chapter
  {
    \dbf_contents_entry:nnnnn { 0 } { \l_dbf_line_dim }
      { \bfseries \dbf_size:ee { \dbf_token:n { ratio.lead } } { 1.2 } \dbf_contents_color:n { dbf-heading } }
  }
\cs_new_protected:Npn \dbf_contents_line:nn #1#2 % level, space above
  { \dbf_contents_entry:nnnnn {#1} {#2} { \dbf_contents_color:n { dbf-text } } }
\cs_set_protected:Npn \l@section { \dbf_contents_line:nn { 1 } { .125\l_dbf_line_dim } }
\cs_set_protected:Npn \l@subsection { \dbf_contents_line:nn { 2 } { .125\l_dbf_line_dim } }
\cs_set_protected:Npn \l@subsubsection { \dbf_contents_line:nn { 3 } { .125\l_dbf_line_dim } }
\cs_set_protected:Npn \l@paragraph { \dbf_contents_line:nn { 4 } { .125\l_dbf_line_dim } }
\cs_set_protected:Npn \l@subparagraph { \dbf_contents_line:nn { 5 } { .125\l_dbf_line_dim } }
\cs_set_protected:Npn \l@figure { \dbf_contents_line:nn { 1 } { .5\l_dbf_line_dim } }
\cs_set_protected:Npn \l@table { \dbf_contents_line:nn { 1 } { .5\l_dbf_line_dim } }

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 10  Paragraph-like elements, lists and footnotes
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% The first, larger paragraph of a chapter or section.
\NewDocumentEnvironment { lead } { }
  { \par \dbf_lead_font: \ignorespaces }
  { \par }


% --- Lists

% Blue bullets and numbers; the items stand closer together than paragraphs. The sentence before a
% list stays on the same page.
\dim_set:Nn \leftmargini   { 1.4\l_dbf_base_dim }
\dim_set:Nn \leftmarginii  { 1.4\l_dbf_base_dim }
\dim_set:Nn \leftmarginiii { 1.4\l_dbf_base_dim }
\dim_set:Nn \leftmarginiv  { 1.4\l_dbf_base_dim }
\dim_set:Nn \labelsep { .5em }
\cs_new_protected:Npn \dbf_list_spacing:n #1
  {
    \dim_set:Nn \leftmargin {#1}
    \dbf_widen_label_column:
    \dim_set:Nn \labelwidth { \leftmargin - \labelsep }
    \skip_set:Nn \topsep { 0pt }
    \skip_set:Nn \partopsep { 0pt }
    \skip_set:Nn \parsep { .25\l_dbf_line_dim }
    \skip_set:Nn \itemsep { 0pt }
  }
\cs_set_protected:Npn \@listi { \dbf_list_spacing:n { \leftmargini } }
\cs_set_eq:NN \@listI \@listi
\cs_set_protected:Npn \@listii { \dbf_list_spacing:n { \leftmarginii } }
\cs_set_protected:Npn \@listiii { \dbf_list_spacing:n { \leftmarginiii } }
\cs_set_protected:Npn \@listiv { \dbf_list_spacing:n { \leftmarginiv } }
\@listi
\@beginparpenalty = 10000 \scan_stop:
\@itempenalty = -50 \scan_stop:
\@endparpenalty = -100 \scan_stop:
\EditInstance { item } { basic } { label-format = \dbf_label:n {#1} }
\EditInstance { item } { description }
  { label-format = \cs_set_eq:NN \footnote \dbf_lost_footnote: \normalfont \bfseries #1 }
\AddToHook { env/enumerate/begin } [ dbfdoc ]
  {
    \tl_set:Nn \l_dbf_label_style_tl { \normalfont \color { dbf-ornament-text } }
    \dbf_labels_begin:
  }
\AddToHook { env/enumerate/end } [ dbfdoc ] { \dbf_labels_end: }
% The first item does not stand alone at the foot of a page.
\int_new:N \l_dbf_item_int
\clist_map_inline:nn { itemize , enumerate , description }
  {
    \AddToHook { env/#1/begin } [ dbfdoc ] { \int_zero:N \l_dbf_item_int }
    % An item with a list of its own is tall enough.
    \AddToHook { env/#1/after } [ dbfdoc ]
      { \int_compare:nNnT \l_dbf_item_int = 1 { \int_set:Nn \l_dbf_item_int { 2 } } }
  }
\AddToHook { cmd/item/before } [ dbfdoc ]
  {
    \int_incr:N \l_dbf_item_int
    \@itempenalty = \int_compare:nNnTF \l_dbf_item_int = 2 { 10000 } { -50 } \scan_stop:
  }
% The bullet of Facit is very small; the one of Inter is easier to see.
\cs_set_nopar:Npn \labelitemi { \color { dbf-ornament } \dbfidentifierfont \textbullet }
\cs_set_nopar:Npn \labelitemii { \normalfont \color { dbf-ornament } \textendash }
\cs_set_eq:NN \labelitemiii \labelitemi
\cs_set_eq:NN \labelitemiv \labelitemii
\cs_set_nopar:Npn \labelenumi { \theenumi. }
\cs_set_nopar:Npn \labelenumii { \theenumii ) }
\cs_set_nopar:Npn \labelenumiii { \theenumiii. }

% --- Footnotes

% The number of a note stands in the margin, in the size of the note.
\NewSocketPlug { fntext/mark } { dbfdoc }
  {
    \bool_if:NTF \l_dbf_hang_bool
      { \dbf_hang:n { \@thefnmark } }
      { \hbox_to_wd:nn { 1.6em } { \@thefnmark \hfil } }
  }
\AtBeginDocument { \AssignSocketPlug { fntext/mark } { dbfdoc } }
\AddToHook { fntext/para } [ dbfdoc ]
  { \UseInstance { para } { dbf } { } \dbf_short_lines: \color { dbf-text } }
\skip_set:Nn { \skip \footins } { 1.5\l_dbf_line_dim }
\dim_set:Nn \footnotesep { .9\l_dbf_line_dim }
\cs_set_protected:Npn \footnoterule
  {
    \kern -4bp
    { \color { dbf-border } \hrule width 20mm height .75bp }
    \kern 3.25bp
  }
\counterwithout { footnote } { chapter }
% The margin belongs to the numbers of the headings; notes would leave the page there.
\msg_new:nnn { dbfdoc } { margin-note }
  { There~is~no~room~for~notes~in~the~margin.~Write~a~footnote~or~a~notice. }
\RenewDocumentCommand \marginpar { o +m } { \msg_error:nn { dbfdoc } { margin-note } }

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 11  Pictures, tables and their captions
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Figures and tables are counted through the whole document: "Tabelle 4" is easier to find than
% "Tabelle 2.3".
\counterwithout { figure } { chapter }
\counterwithout { table } { chapter }
\counterwithout { equation } { chapter }

% Floats: near their place in the text, never more than a page full of them. In the structure they
% stand where the text speaks of them, not at the end of the document.
\cs_set_nopar:Npn \fps@figure { htbp }
\cs_set_nopar:Npn \fps@table { htbp }
\cs_set_nopar:Npn \topfraction { .85 }
\cs_set_nopar:Npn \bottomfraction { .6 }
\cs_set_nopar:Npn \textfraction { .1 }
\cs_set_nopar:Npn \floatpagefraction { .7 }
\skip_set:Nn \floatsep { 1.5\l_dbf_line_dim }
\skip_set:Nn \textfloatsep { 2\l_dbf_line_dim }
\skip_set:Nn \intextsep { 1.5\l_dbf_line_dim }
\skip_set:Nn \@fptop { 0pt }
\skip_set:Nn \@fpsep { 2\l_dbf_line_dim }
\cs_set_nopar:Npn \@floatboxreset { \reset@font \normalsize \@setminipage \dbf_paragraphs: }
% LaTeX puts a float between two spaces of its own and does not notice others: beside a box or a
% heading, two spaces would add up. So the space before the float is taken back; it returns if the
% float goes to another page. After a float that stands here, the space becomes that below a block.
\skip_new:N \l_dbf_before_skip
\bool_new:N \g_dbf_float_here_bool
\clist_map_inline:nn { figure , table }
  {
    \AddToHook { env/#1/before } [ dbfdoc ]
      {
        \skip_zero:N \l_dbf_before_skip
        \mode_if_vertical:T
          {
            \skip_set:Nn \l_dbf_before_skip { \lastskip }
            \dim_compare:nNnTF \l_dbf_before_skip > { 0pt }
              { \skip_vertical:n { -\l_dbf_before_skip } } { \skip_zero:N \l_dbf_before_skip }
            \skip_vertical:n { 0pt }
          }
      }
    \AddToHook { env/#1/after } [ dbfdoc ]
      {
        \mode_if_vertical:T
          {
            \bool_if:NTF \g_dbf_float_here_bool
              { \skip_vertical:n { \parskip - \intextsep } \nobreak \dbf_space_below:n { .75\l_dbf_line_dim } }
              { \skip_vertical:N \l_dbf_before_skip }
          }
        \bool_gset_false:N \g_dbf_float_here_bool
      }
  }
% Only the output routine sees where the float went: the last thing it writes after such a float is a
% space of -\parskip.
\cs_new_protected:Npn \dbf_check_float:
  {
    \bool_gset:Nn \g_dbf_float_here_bool
      { \dim_compare_p:nNn \parskip > { 0pt } && \dim_compare_p:nNn \lastskip = { -\parskip } }
  }
% If floats leave no room for a line of text, LaTeX gives them the page and starts the next one. The
% same has to happen if they leave too little room for a block, or for a heading with the lines below
% it: TeX would let them run over the foot of the page. So they wait for the next page.
\cs_new_protected:Npn \dbf_check_room:
  {
    \bool_lazy_and:nnT
      { \int_compare_p:nNn \outputpenalty > { -10001 } }
      { ! ( \tl_if_empty_p:N \@toplist && \tl_if_empty_p:N \@botlist ) }
      {
        \vbox_set:Nn \l_tmpa_box { \vbox_unpack:N \@cclv }
        \dim_compare:nNnT
          { \box_ht:N \l_tmpa_box + \dim_max:nn { 0pt } { \box_dp:N \l_tmpa_box - \maxdepth } }
          > { \box_ht:N \@cclv + .01pt }
          {
            \vbox_unpack_drop:N \@cclv
            \@reinserts   % their footnotes
            \int_compare:nNnT \outputpenalty < { 10000 } { \penalty \outputpenalty }
            \vbox_set:Nn \@cclv { }
          }
      }
  }
\AtBeginDocument
  { \output \exp_after:wN { \exp_after:wN \dbf_check_room: \tex_the:D \output \dbf_check_float: } }
\keys_if_exist:nnTF { __tag / setup } { float/here }
  { \tagpdfsetup { float/here } }
  { \bool_if_exist:NT \g__tag_float_sect_bool { \bool_gset_false:N \g__tag_float_sect_bool } }
% PDF 1.7 has no tag for floats; the kernel takes "Note", which can sound like a footnote. A plain
% container says nothing wrong. PDF 2.0 has "Aside", which the kernel uses under the name "float".
\tl_new:N \l_dbf_float_tag_tl
\pdf_version_compare:NnTF < { 2.0 }
  {
    \tl_set:Nn \l_dbf_float_tag_tl { Div }
    \tl_map_inline:nn { { float/figure } { float/table } { float/generic } }
      { \cs_if_exist:cT { l__tag_name_#1_tl } { \AssignStructureRole {#1} { Div } } }
  }
  { \tl_set:Nn \l_dbf_float_tag_tl { float } }

% Captions: the label in Semibold, no colon, ragged right, words divided only if nothing else helps.
% Below a picture, above a table or chart.
\bool_new:N \l_dbf_chart_bool
\bool_new:N \l_dbf_caption_above_bool
\cs_new_protected:Npn \dbf_caption_font:
  { \normalfont \small \color { dbf-text } \hyphenpenalty = 2000 \exhyphenpenalty = 2000 \scan_stop: }
\AddToHook { begindocument/end } [ dbfdoc/caption ]
  {
    \cs_set_protected:Npn \@makecaption #1#2
      {
        \par
        \bool_set:Nn \l_dbf_caption_above_bool
          { \l_dbf_chart_bool || \str_if_eq_p:ee { \@captype } { table } }
        \bool_if:NF \l_dbf_caption_above_bool { \nobreak \vskip .5\l_dbf_line_dim }
        \UseTaggingSocket { caption/begin } { \@current@float@struct }
        \group_begin:
          \dbf_caption_font:
          \skip_zero:N \parskip
          \bool_if:NTF \l_dbf_caption_above_bool
            { \dbf_short_lines: \dim_set_eq:NN \l_dbf_first_height_dim \topskip }
            { \dim_compare:nNnT \hsize > { 26em } { \skip_add:Nn \rightskip { \hsize - 26em } } }
          \UseTaggingSocket { caption/label/begin }
          \noindent
          { \bfseries #1 }
          \UseTaggingSocket { caption/label/end }
          \hskip .6em
          \UseTaggingSocket { para/begin }
          #2
          \par
        \group_end:
        \UseTaggingSocket { caption/end }
        \bool_if:NT \l_dbf_caption_above_bool { \nobreak \vskip .5\l_dbf_line_dim }
      }
  }

% --- Pictures


% Without a caption there is no number that \autoref could name.
\msg_new:nnn { dbfdoc } { label }
  { The~label~"#1"~needs~a~caption. }
\cs_new_protected:Npn \dbf_check_label:
  {
    \bool_lazy_and:nnT { \tl_if_empty_p:N \l_dbf_caption_tl } { ! \tl_if_empty_p:N \l_dbf_label_tl }
      { \msg_error:nnV { dbfdoc } { label } \l_dbf_label_tl }
  }

\bool_new:N \l_dbf_decorative_bool
\bool_new:N \l_dbf_wide_bool
\bool_new:N \l_dbf_beside_bool
\bool_new:N \l_dbf_frame_bool
\bool_new:N \l_dbf_long_bool
\tl_new:N \l_dbf_caption_tl
\tl_new:N \l_dbf_source_tl
\tl_new:N \l_dbf_label_tl
\tl_new:N \l_dbf_width_tl
\tl_new:N \l_dbf_place_tl
\int_new:N \g_dbf_wide_int
\keys_define:nn { dbfdoc / image }
  {
    alt .tl_set:N = \l_dbf_alt_tl ,
    decorative .bool_set:N = \l_dbf_decorative_bool ,
    caption .tl_set:N = \l_dbf_caption_tl ,
    short .tl_set:N = \l_dbf_short_tl ,
    source .tl_set:N = \l_dbf_source_tl ,
    label .tl_set:N = \l_dbf_label_tl ,
    width .tl_set:N = \l_dbf_width_tl ,
    wide .bool_set:N = \l_dbf_wide_bool ,
    beside .bool_set:N = \l_dbf_beside_bool ,
    frame .bool_set:N = \l_dbf_frame_bool ,
    place .tl_set:N = \l_dbf_place_tl ,
    here .meta:n = { place = here } ,
    here .value_forbidden:n = true ,
  }
\cs_new_protected:Npn \dbf_reset_keys:
  {
    \tl_clear:N \l_dbf_alt_tl
    \tl_clear:N \l_dbf_caption_tl
    \tl_clear:N \l_dbf_short_tl
    \tl_clear:N \l_dbf_source_tl
    \tl_clear:N \l_dbf_label_tl
    \tl_clear:N \l_dbf_width_tl
    \tl_set:Nn \l_dbf_place_tl { htbp }
    \bool_set_false:N \l_dbf_decorative_bool
    \bool_set_false:N \l_dbf_wide_bool
    \bool_set_false:N \l_dbf_beside_bool
    \bool_set_false:N \l_dbf_frame_bool
    \bool_set_false:N \l_dbf_long_bool
  }

% \image[alt={…}, caption={…}, source={…}, label=…, width=…, wide, beside, frame, here]{file}
\NewDocumentCommand \image { O{} m }
  {
    \group_begin:
      \dbf_reset_keys:
      \keys_set:nn { dbfdoc / image } {#1}
      \dbf_check_label:
      \bool_lazy_and:nnT { \tl_if_empty_p:N \l_dbf_alt_tl } { \bool_not_p:n { \l_dbf_decorative_bool } }
        { \msg_error:nnn { dbf } { no-alt } {#2} }
      \dbf_block:nn { figure } { \dbf_image:n {#2} }
    \group_end:
  }
\cs_new_protected:Npn \dbf_image:n #1
  {
    \bool_if:NTF \l_dbf_beside_bool
      { \dbf_image_beside:n {#1} }
      {
        \tl_if_empty:NT \l_dbf_width_tl
          { \tl_set:Nn \l_dbf_width_tl { \bool_if:NTF \l_dbf_wide_bool { \dbf_wide_width: } { \linewidth } } }
        \bool_if:NTF \l_dbf_wide_bool
          { \dbf_wide:n { \dbf_image_file:n {#1} } }
          { \noindent \dbf_image_file:n {#1} }
        \par
        \dbf_print_caption:
        \dbf_print_source:
      }
  }
% The picture itself. The kernel tags it with its alternative text or as decoration. A tall picture gets
% smaller, so that the page has room for its caption and source.
\cs_new_protected:Npn \dbf_image_file:n #1
  {
    \dbf_framed:n
      {
        \use:e
          {
            \exp_not:N \includegraphics
              [
                \bool_if:NTF \l_dbf_decorative_bool { artifact } { alt = { \exp_not:V \l_dbf_alt_tl } } ,
                width = \exp_not:V \l_dbf_width_tl ,
                height = \dim_eval:n { \textheight - 5\l_dbf_line_dim } , keepaspectratio
              ]
          }
          {#1}
      }
  }
% A grey hairline around screenshots and other pictures with a white edge.
\cs_new_protected:Npn \dbf_framed:n #1
  {
    \bool_if:NTF \l_dbf_frame_bool
      {
        \hbox_set:Nn \l_dbf_picture_box {#1}
        \hbox_to_zero:n { \box_use:N \l_dbf_picture_box \hss }
        \dbf_artifact:n
          {
            \color { dbf-border }
            \dbf_frame:nnn { \box_wd:N \l_dbf_picture_box } { \box_ht_plus_dp:N \l_dbf_picture_box } { .75bp }
          }
      }
      {#1}
  }
\cs_new_protected:Npn \dbf_frame:nnn #1#2#3 % width, height, thickness
  {
    \vbox_to_ht:nn {#2}
      {
        \dim_set:Nn \hsize {#1}
        \skip_zero:N \lineskip
        \hrule height #3 depth 0pt width #1
        \nointerlineskip
        \hbox_to_wd:nn {#1}
          {
            \vrule width #3 height \dim_eval:n { #2 - #3 * 2 } depth 0pt
            \hfil
            \vrule width #3 height \dim_eval:n { #2 - #3 * 2 } depth 0pt
          }
        \nointerlineskip
        \hrule height #3 depth 0pt width #1
      }
  }
% The caption beside the picture, for pictures in portrait format.
\cs_new_protected:Npn \dbf_image_beside:n #1
  {
    \tl_if_empty:NT \l_dbf_width_tl { \tl_set:Nn \l_dbf_width_tl { .5\linewidth } }
    \hbox_set:Nn \l_tmpa_box { \dbf_image_file:n {#1} }
    \dbf_box_set:Nnn \l_tmpb_box { \linewidth - \box_wd:N \l_tmpa_box - 6mm }
      { \dbf_print_caption: \dbf_print_source: }
    \dbf_put_line:n
      { \box_use_drop:N \l_tmpa_box \hskip 6mm \raise \dim_eval:n { \box_dp:N \l_tmpb_box } \box_use_drop:N \l_tmpb_box }
  }
\cs_new_protected:Npn \dbf_print_caption:
  {
    \tl_if_empty:NF \l_dbf_caption_tl
      {
        \tl_if_empty:NT \l_dbf_short_tl { \tl_set_eq:NN \l_dbf_short_tl \l_dbf_caption_tl }
        \use:e { \exp_not:N \caption [ { \exp_not:V \l_dbf_short_tl } ] { \exp_not:V \l_dbf_caption_tl } }
        \tl_if_empty:NF \l_dbf_label_tl { \exp_args:NV \label \l_dbf_label_tl }
      }
  }
% Where a picture or the data of a table come from, on a line of its own.
\cs_new_protected:Npn \dbf_print_source:
  {
    \tl_if_empty:NF \l_dbf_source_tl
      {
        \par \nobreak
        \group_begin:
          \dbf_caption_font: \color { dbf-text-muted } \skip_zero:N \parskip \dbf_short_lines:
          \noindent \l_dbf_source_tl \par
        \group_end:
      }
  }

% Pictures and tables that use the wide margin, too. On both sides of the paper the wide margin is
% the outer one; the page is known from the last run.
\cs_new:Npn \dbf_wide_width:
  {
    \dim_max:nn { \linewidth }   % on a page in landscape format
      { \l_dbf_measure_dim + \bool_if:NTF \l_dbf_hang_bool { \l_dbf_outer_dim - 20mm } { 0pt } }
  }
\cs_new_protected:Npn \dbf_wide:n #1
  {
    \noindent
    \int_gincr:N \g_dbf_wide_int
    \exp_args:Ne \RecordProperties { dbfdoc/wide/\int_use:N \g_dbf_wide_int } { page }
    \hbox_to_wd:nn { \linewidth }
      {
        \bool_lazy_and:nnF
          { \l_dbf_twoside_bool }
          { \int_if_odd_p:n { \property_ref:een { dbfdoc/wide/\int_use:N \g_dbf_wide_int } { page } { 1 } } }
          { \kern \dim_eval:n { \linewidth - \dbf_wide_width: } }
        #1
        \hss
      }
  }

% A picture or table with its caption: as a float, or exactly here.
\cs_new_protected:Npn \dbf_block:nn #1#2 % figure or table, material
  {
    \par
    \cs_set_eq:NN \footnote \dbf_lost_footnote:
    \cs_set_eq:NN \footnotetext \dbf_lost_footnote:
    \str_if_eq:VnTF \l_dbf_place_tl { here }
      {
        \tag_struct_begin:n { tag = \l_dbf_float_tag_tl }
        \group_begin:
          \cs_set_nopar:Npn \@captype {#1}
          \tl_set:Ne \@current@float@struct { \tag_get:n { struct_num } }
          \dbf_box_set:Nnn \l_tmpa_box { \linewidth }
            { \skip_zero:N \parskip \MakeLinkTarget * { #1.struct.\@current@float@struct } #2 }
          \dbf_check_height:N \l_tmpa_box
          \dbf_space_after_text:n { \box_ht_plus_dp:N \l_tmpa_box }
          \nointerlineskip
          \skip_vertical:N \parskip
          \box_move_right:nn { \@totalleftmargin } { \box_use:N \l_tmpa_box }
        \group_end:
        \tag_struct_end:
        \dbf_space_below:n { .75\l_dbf_line_dim }
      }
      {
        \use:e { \exp_not:N \begin {#1} [ \l_dbf_place_tl ] }
          #2
        \end {#1}
      }
  }

% --- Tables

% \begin{datatable}[caption={…}, source={…}, label=…, header-rows=1, header-columns=1, long, …]{Xrr}
%   Position & 2025 & 2026 \\
%   \groupheading{Einnahmen} \\
%   Beiträge & 70,00 & 80,00 \\
%   \total Summe & 70,00 & 80,00 \\
% \end{datatable}
%
% A table takes the full width: a column X takes the room that the others leave. Hairlines
% separate the rows, without fills and vertical lines; more space sets the groups apart. The
% environment tells the kernel which cells are headers, so that a screen reader names row and column
% with every cell.
\tl_new:N \l_dbf_head_tl
\dim_new:N \g_dbf_table_x_dim
\keys_define:nn { dbfdoc / table }
  {
    caption .tl_set:N = \l_dbf_caption_tl ,
    short .tl_set:N = \l_dbf_short_tl ,
    source .tl_set:N = \l_dbf_source_tl ,
    label .tl_set:N = \l_dbf_label_tl ,
    header-rows .int_set:N = \l_dbf_header_rows_int ,
    header-columns .int_set:N = \l_dbf_header_columns_int ,
    long .bool_set:N = \l_dbf_long_bool ,
    wide .bool_set:N = \l_dbf_wide_bool ,
    place .tl_set:N = \l_dbf_place_tl ,
    here .meta:n = { place = here } ,
    here .value_forbidden:n = true ,
  }
\msg_new:nnnn { dbfdoc } { table-header }
  { The~table~"#1"~has~no~header~cells. }
  { Without~header~cells,~screen~readers~cannot~say~what~a~cell~means.~Set~header-rows~or~header-columns. }

% A trial run only measures: it writes no tags, and all counters get their values back.
\tl_new:N \l_dbf_counters_tl
\cs_new_protected:Npn \dbf_trial:n #1
  {
    \group_begin:
      \SuspendTagging { \dbf_trial:n }
      \cs_set:Npn \@elt ##1 { \int_gset:cn { c@##1 } { \int_use:c { c@##1 } } }
      \tl_set:Ne \l_dbf_counters_tl { \cl@@ckpt }
      \cs_set_eq:NN \@elt \scan_stop:
      #1
      \l_dbf_counters_tl
      \ResumeTagging { \dbf_trial:n }
    \group_end:
  }

% Columns with a given or free width are ragged right, too.
\cs_new_protected:Npn \dbf_cell_paragraphs:
  {
    \UseInstance { para } { dbf } { }
    \hyphenpenalty = 300 \scan_stop:
    \int_set:Nn \l_dbf_code_hyphen_int { 9000 }
    \arraybackslash
  }
\cs_set:Npn \tabularxcolumn #1
  { > { \dim_gset_eq:NN \g_dbf_table_x_dim \TX@col@width \dbf_cell_paragraphs: } p {#1} }

% M: the first column of a wide table, as wide as the margin; so the second one starts where the text
% starts. Large type may need more room: then the column is as wide as the longest word in it.
\dim_new:N \g_dbf_margin_column_dim
\newcolumntype { M } { > { \dbf_cell_paragraphs: } p { \g_dbf_margin_column_dim } }
\cs_new_protected:Npn \dbf_table_margin_column:
  {
    \dim_gset:Nn \g_dbf_margin_column_dim
      {
        \bool_if:NTF \l_dbf_hang_bool
          { \l_dbf_outer_dim - 20mm - 2\tabcolsep } { .25\linewidth }
      }
    \dbf_trial:n
      {
        \int_zero:N \l_dbf_row_int
        \seq_map_inline:Nn \l_dbf_rows_seq
          {
            \int_incr:N \l_dbf_row_int
            \seq_set_split:Nnn \l_dbf_cells_seq { & } {##1}
            \seq_get_left:NN \l_dbf_cells_seq \l_tmpa_tl
            \bool_lazy_or:nnF
              { \tl_if_head_eq_meaning_p:VN \l_tmpa_tl \groupheading }
              { \tl_if_head_eq_meaning_p:VN \l_tmpa_tl \multicolumn }
              { \dbf_table_margin_cell:V \l_tmpa_tl }
          }
      }
  }
\cs_new_protected:Npn \dbf_table_margin_cell:n #1 % in lines of one word each
  {
    \vbox_set:Nn \l_dbf_trial_box
      {
        \dim_set:Nn \hsize { 1sp }
        \hfuzz = \maxdimen
        \hbadness = 10000 \scan_stop:
        \dbf_cell_paragraphs:
        \hyphenpenalty = 10000 \scan_stop:
        \int_set:Nn \l_dbf_code_hyphen_int { 10000 }
        \cs_set_eq:NN \footnote \use_none:n
        \cs_set_eq:NN \label \use_none:n
        \int_compare:nNnF \l_dbf_row_int > \l_dbf_header_rows_int { \bfseries }
        \noindent #1 \par
      }
    \dim_gset:Nn \g_dbf_margin_column_dim
      {
        \dim_max:nn { \g_dbf_margin_column_dim } { \dbf_trial_width:n { widest_line } }
      }
  }
\cs_generate_variant:Nn \dbf_table_margin_cell:n { V }

\NewDocumentEnvironment { datatable } { O{} m +b }
  {
    \group_begin:
      \dbf_reset_keys:
      \int_set:Nn \l_dbf_header_rows_int { 1 }
      \int_set:Nn \l_dbf_header_columns_int { 1 }
      \keys_set:nn { dbfdoc / table } {#1}
      \dbf_check_label:
      \int_compare:nNnT { \l_dbf_header_rows_int + \l_dbf_header_columns_int } < { 1 }
        { \msg_error:nnV { dbfdoc } { table-header } \l_dbf_caption_tl }
      \dbf_table_prepare:nn {#2} {#3}
      \dbf_table_place:n { table }
    \group_end:
  }
  { }

% Takes the body apart: cells of header rows and total rows get their weight, every row its line.
\cs_new_protected:Npn \dbf_table_prepare:nn #1#2 % columns, body
  {
    \tl_set:Nn \l_dbf_columns_tl { @{} #1 @{} }
    % Figures in columns that are aligned on the right have equal widths, so that they stand exactly
    % below one another.
    \tl_replace_all:Nnn \l_dbf_columns_tl { r } { > { \dbf_equal_figures: } r }
    \dbf_table_rows:n {#2}
    \tl_clear:N \l_dbf_head_tl
    \tl_clear:N \l_dbf_body_tl
    \seq_clear:N \l_dbf_groups_seq
    \tl_clear:N \l_dbf_group_tl
    \bool_set_true:N \l_dbf_first_row_bool
    \int_compare:nNnTF \l_dbf_header_rows_int > 0
      { \tl_set:Nn \l_dbf_head_tl { \dbf_table_top: } }
      { \tl_set:Nn \l_dbf_body_tl { \dbf_table_top: } }
    \seq_map_inline:Nn \l_dbf_rows_seq
      {
        \int_incr:N \l_dbf_row_int
        \int_compare:nNnTF \l_dbf_row_int > \l_dbf_header_rows_int
          {
            \int_compare:nNnT \l_dbf_row_int > { \l_dbf_header_rows_int + 1 }
              { \dbf_table_end_row:n {##1} }
            \tl_if_head_eq_meaning:nNTF {##1} \total
              { \tl_clear:N \l_dbf_group_tl \dbf_table_total:n {##1} }
              { \tl_put_right:Nn \l_dbf_body_tl {##1} }
            \bool_set:Nn \l_dbf_group_bool { \tl_if_head_eq_meaning_p:nN {##1} \groupheading }
            \bool_if:NT \l_dbf_group_bool
              {
                \seq_put_right:Ne \l_dbf_groups_seq { \tl_item:nn {##1} { 2 } }
                \tl_set:Ne \l_dbf_group_tl { \seq_count:N \l_dbf_groups_seq }
              }
          }
          {
            \dbf_table_strong_cells:n {##1}
            \tl_put_right:NV \l_dbf_head_tl \l_dbf_row_tl
            \tl_put_right:Nn \l_dbf_head_tl
              { \\ \dbf_table_line:nnnn { dbf-border-control } { .75bp } { 0pt } { 10000 } }
          }
      }
    \int_compare:nNnT \l_dbf_row_int > \l_dbf_header_rows_int { \dbf_table_end_row:n { } }
  }
% The line below a row is written when the next row is known. Rows and heading of a group stand
% together without a line; there is more space above the heading. A total gets a darker line above it.
%
% In a long table, a page may end after a row, but not after the heading of a group or before a total.
% Like the lines of a paragraph, the first and the last row of a group do not stand alone. Lua sees how
% high they are: the penalty 1 stands after a first row, 2 before a last one, 3 between two rows that
% are both. A mark tells the group that goes on after a row.
\bool_new:N \l_dbf_group_bool       % the row is the heading of a group
\bool_new:N \l_dbf_first_row_bool   % the row is the first one after a heading or header
\seq_new:N \l_dbf_groups_seq        % the headings of the groups
\tl_new:N \l_dbf_group_tl           % the number of the current group or nothing
\newmarks \g_dbf_group_marks
\cs_new_protected:Npn \dbf_table_end_row:n #1 % next row
  {
    \tl_put_right:Nn \l_dbf_body_tl { \\ }
    \tl_if_head_eq_meaning:nNT {#1} \groupheading { \tl_clear:N \l_dbf_group_tl }
    \tl_put_right:Ne \l_dbf_body_tl
      {
        \noalign { \marks \g_dbf_group_marks { \tl_if_blank:nF {#1} { \l_dbf_group_tl } } }
        \bool_if:NTF \l_dbf_group_bool
          { \noalign { \exp_not:N \nobreak } }
          {
            \exp_not:N \dbf_table_line:nnnn
            \tl_if_blank:nTF {#1}
              { { dbf-border } { .5bp } { \exp_not:n { .3\l_dbf_line_dim } } { 10000 } }
              {
                \tl_if_head_eq_meaning:nNTF {#1} \total
                  { { dbf-text } { 1bp } { 0pt } { 10000 } }
                  {
                    { dbf-border } { .5bp }
                    \tl_if_head_eq_meaning:nNTF {#1} \groupheading
                      { { \exp_not:n { .9\l_dbf_line_dim } } { 0 } }
                      {
                        { 0pt }
                        {
                          \int_eval:n
                            {
                              \bool_if:NT \l_dbf_first_row_bool { 1 + }
                              \exp_args:Ne \dbf_table_if_group_ends:nTF
                                { \seq_item:Nn \l_dbf_rows_seq { \l_dbf_row_int + 1 } } { 2 } { 0 }
                            }
                        }
                      }
                  }
              }
          }
      }
    \bool_set_eq:NN \l_dbf_first_row_bool \l_dbf_group_bool
  }
\prg_new_conditional:Npnn \dbf_table_if_group_ends:n #1 { TF } % the row after the next one
  {
    \bool_lazy_or:nnTF { \tl_if_blank_p:n {#1} } { \tl_if_head_eq_meaning_p:nN {#1} \groupheading }
      { \prg_return_true: } { \prg_return_false: }
  }
% A total: Semibold.
\cs_new_protected:Npn \dbf_table_total:n #1
  {
    \exp_args:No \dbf_table_strong_cells:n { \use_none:n #1 }
    \tl_put_right:NV \l_dbf_body_tl \l_dbf_row_tl
  }

% Lines between the rows, as artifacts, with the padding of the cells above them. The padding below a
% line is part of the next row: so the first row of a page has the same distance from the repeated
% header as all others.
\cs_new:Npn \dbf_table_line:nnnn #1#2#3#4 { \noalign { \dbf_table_line_draw:nnnn {#1} {#2} {#3} {#4} } }
\dim_new:N \l_dbf_table_shift_dim   % how far a long table stands to the left of the text
\cs_new_protected:Npn \dbf_table_line_draw:nnnn #1#2#3#4 % colour, thickness, space below, penalty for a page break
  {
    \nobreak
    \kern .3\l_dbf_line_dim
    \tag_mc_begin:n { artifact }
    \dim_compare:nNnTF \l_dbf_table_shift_dim = { 0pt }
      { { \color {#1} \hrule height #2 depth 0pt } }
      {
        \nointerlineskip
        \box_move_left:nn { \l_dbf_table_shift_dim }
          { \hbox:n { \color {#1} \vrule width \linewidth height #2 depth 0pt } }
      }
    \tag_mc_end:
    \nobreak
    \kern #3 \scan_stop:
    \penalty #4 \scan_stop:
  }
% The first row needs no padding above it.
\cs_new:Npn \dbf_table_top: { \noalign { \kern -.3\l_dbf_line_dim } }

\cs_new_protected:Npn \dbf_table_setup:
  {
    \cs_set_nopar:Npn \arraystretch { 1 }
    \dim_set:Nn \extrarowheight { .3\l_dbf_line_dim }
    \dim_set:Nn \tabcolsep { .6667\l_dbf_base_dim }
    \dbf_table_headers:
  }
\cs_new_protected:Npn \dbf_table:
  {
    \par
    \tagpdfparaOff
    \group_begin:
      \skip_zero:N \parskip
      \dbf_table_setup:
      \bool_if:NTF \l_dbf_wide_bool
        { \dbf_wide:n { \dim_set:Nn \linewidth { \dbf_wide_width: } \dbf_table_typeset: } }
        { \noindent \dbf_table_typeset: }
      \par
    \group_end:
    \tagpdfparaOn
  }
\cs_new_protected:Npn \dbf_table_typeset:
  {
    \tl_if_in:NnT \l_dbf_columns_tl { M } { \dbf_table_margin_column: }
    \tl_if_in:NnTF \l_dbf_columns_tl { X }
      {
        \use:e
          {
            \exp_not:n { \begin { tabularx } { \linewidth } } { \exp_not:V \l_dbf_columns_tl }
              \exp_not:V \l_dbf_head_tl \exp_not:V \l_dbf_body_tl
            \exp_not:n { \end { tabularx } }
          }
      }
      {
        \use:e
          {
            \exp_not:n { \begin { tabular* } { \linewidth } }
              { \exp_not:n { @{} @{ \extracolsep { \fill } } } \exp_not:V \l_dbf_columns_tl }
              \exp_not:V \l_dbf_head_tl \exp_not:V \l_dbf_body_tl
            \exp_not:n { \end { tabular* } }
          }
      }
  }
% A trial run finds the width of the X columns and the height of the table. A table that is taller than
% a page would lose its last rows. So it goes on over several pages, as it can happen in the editions
% with large type; the same is true of a chart. The caption, the header and the first rows of a long
% table stay together, and so do its last rows and its source. The text before the table ends first: a
% paragraph in the trial run would end it without its tags.
\tl_new:N \l_dbf_table_type_tl        % table or figure
\dim_new:N \g_dbf_table_start_dim
\dim_new:N \g_dbf_table_source_dim
\cs_new_protected:Npn \dbf_table_trial:
  {
    \par
    \dbf_trial:n
      {
        \cs_set_eq:NN \@captype \l_dbf_table_type_tl
        \dbf_box_set:Nnn \l_dbf_trial_box { \linewidth } { \dbf_print_source: }
        \dim_gset:Nn \g_dbf_table_source_dim
          { \box_ht_plus_dp:N \l_dbf_trial_box \tl_if_empty:NF \l_dbf_source_tl { + .5\l_dbf_line_dim } }
        \dbf_box_set:Nnn \l_dbf_trial_box { \linewidth } { \dbf_print_caption: }
        \dim_gset:Nn \g_dbf_table_start_dim { \box_ht_plus_dp:N \l_dbf_trial_box }
        \dbf_table_setup:
        \bool_if:NT \l_dbf_wide_bool { \dim_set:Nn \linewidth { \dbf_wide_width: } }
        \hbox_set:Nn \l_dbf_trial_box { \dbf_table_typeset: }
        \bool_gset:Nn \g_dbf_fits_bool
          {
            ! \dim_compare_p:nNn
              { \g_dbf_table_start_dim + \box_ht_plus_dp:N \l_dbf_trial_box + \g_dbf_table_source_dim }
              > { \textheight }
          }
        \dim_gadd:Nn \g_dbf_table_start_dim { \dbf_table_divide:n { \l_dbf_trial_box } }
      }
  }
% Puts a table or a chart on the page: as a float, exactly here, or over several pages.
\cs_new_protected:Npn \dbf_table_place:n #1 % table or figure
  {
    \tl_set:Nn \l_dbf_table_type_tl {#1}
    \dbf_table_trial:
    \bool_lazy_or:nnF { \l_dbf_long_bool } { \g_dbf_fits_bool }
      {
        \msg_info:nnnV { dbfdoc } { table-gets-long } {#1} \l_dbf_caption_tl
        \bool_set_true:N \l_dbf_long_bool
      }
    \bool_if:NTF \l_dbf_long_bool
      { \dbf_table_long: }
      { \dbf_block:nn {#1} { \dbf_print_caption: \dbf_table: \dbf_print_source: } }
  }
\cs_new:Npn \dbf_table_divide:n #1 % number of the box
  { \lua_now:e { dbf.divide_table ( \int_eval:n {#1} , \int_eval:n { \l_dbf_line_dim } ) } sp }
\msg_new:nnn { dbfdoc } { table-gets-long }
  { The~#1~"#2"~is~taller~than~a~page~and~goes~on~over~several~pages. }
\cs_generate_variant:Nn \msg_info:nnnn { nnnV }

% Tables over several pages: a longtable that repeats its header rows. On both sides of the paper the
% wide margin changes from page to page, but a table cannot. After the table, longtable has forgotten
% that a floating picture takes room on the page; if the page is still the same, the class remembers it.
\dim_new:N \l_dbf_table_room_dim
\int_new:N \l_dbf_table_page_int
\msg_new:nnn { dbfdoc } { wide-and-long }
  { A~table~with~the~option~long~cannot~be~wide~if~the~document~is~printed~on~both~sides~\msg_line_context:. }
\cs_new_protected:Npn \dbf_table_long:
  {
    \exp_args:NnV \regex_match:nnT { \c{footnote} } \l_dbf_head_tl
      { \msg_error:nnn { dbf } { footnote } { in~the~header~of~a~table } }
    \bool_lazy_and:nnT { \l_dbf_wide_bool } { \l_dbf_twoside_bool }
      {
        \msg_warning:nn { dbfdoc } { wide-and-long }
        \bool_set_false:N \l_dbf_wide_bool
        \dbf_table_trial:
      }
    \dbf_space_after_text:n { 0pt }
    \skip_vertical:N \parskip
    \dbf_need_space:n { \g_dbf_table_start_dim + .3\l_dbf_line_dim }   % longtable wants the depth of a line, too
    \tag_struct_begin:n { tag = \l_dbf_float_tag_tl }
    \group_begin:
      \cs_set_eq:NN \@captype \l_dbf_table_type_tl
      \tl_set:Ne \@current@float@struct { \tag_get:n { struct_num } }
      \MakeLinkTarget * { \@captype.struct.\@current@float@struct }
      \dim_compare:nNnTF \@totalleftmargin = { 0pt }
        { \dbf_print_caption: }
        {
          \dbf_box_set:Nnn \l_tmpa_box { \linewidth } { \dbf_print_caption: }
          \box_move_right:nn { \@totalleftmargin } { \box_use_drop:N \l_tmpa_box }
          \nobreak
        }
    \group_end:
    \tagpdfparaOff
    \group_begin:
      \dbf_table_setup:
      \dim_set:Nn \l_dbf_table_shift_dim { -\@totalleftmargin }   % in a list, it stands below the item
      \bool_if:NT \l_dbf_wide_bool
        {
          \dim_set:Nn \l_dbf_table_shift_dim { \dbf_wide_width: - \linewidth }
          \dim_set:Nn \linewidth { \dbf_wide_width: }
        }
      \skip_set:Nn \LTleft { -\l_dbf_table_shift_dim }
      \tl_replace_all:Nne \l_dbf_columns_tl { X }
        { > { \exp_not:N \dbf_cell_paragraphs: } p { \dim_use:N \g_dbf_table_x_dim } }
      \skip_zero:N \LTright
      \skip_zero:N \LTpre
      \skip_zero:N \LTpost
      \tl_if_in:NnF \l_dbf_columns_tl { p }
        { \tl_put_left:Nn \l_dbf_columns_tl { @{ \extracolsep { \fill } } } }
      \cs_set_eq:NN \LTcaptype \l_dbf_table_type_tl
      \int_gdecr:c { c@ \LTcaptype }   % longtable counts what \caption has counted before
      \dbf_table_page_breaks:
      \dim_set_eq:NN \l_dbf_table_room_dim \@colroom
      \int_set_eq:NN \l_dbf_table_page_int \c@page
      \use:e
        {
          \exp_not:n { \begin { longtable } } { \exp_not:V \l_dbf_columns_tl }
            \tl_if_empty:NF \l_dbf_head_tl { \exp_not:V \l_dbf_head_tl \exp_not:N \endhead }
            \exp_not:V \l_dbf_body_tl
            \noalign { \skip_vertical:n { \dim_use:N \g_dbf_table_source_dim } \exp_not:N \nobreak }
          \exp_not:n { \end { longtable } }
        }
      \int_compare:nNnT \c@page = \l_dbf_table_page_int { \dim_gset_eq:NN \@colroom \l_dbf_table_room_dim }
    \group_end:
    \tagpdfparaOn
    \nobreak
    \skip_vertical:n { -\g_dbf_table_source_dim }
    \dbf_print_source:
    \tag_struct_end:
    \dbf_space_below:n { .75\l_dbf_line_dim }
  }
% Between longtable and the page: Lua finds the places where a page may end. If the next page goes on
% with the same group, its heading stands there again, below the repeated header. Screen readers know
% the group from its first page.
\cs_new_protected:Npn \dbf_table_page_breaks:
  {
    \cs_set_eq:NN \dbf_longtable_start: \LT@start
    \cs_set_nopar:Npn \LT@start
      { \dim_set:Nn \l_tmpa_dim { \dbf_table_divide:n { 0 } } \dbf_longtable_start: }
    \cs_set_eq:NN \dbf_longtable_output: \LT@output
    \cs_set_nopar:Npn \LT@output
      {
        \dbf_longtable_output:
        \int_compare:nNnF \outputpenalty < { -\@Mi } { \dbf_table_repeat_group: }   % not at its end
      }
  }
\cs_new_protected:Npn \dbf_table_repeat_group:
  {
    \tl_set:Ne \l_dbf_group_tl { \tex_botmarks:D \g_dbf_group_marks }
    \tl_if_empty:NF \l_dbf_group_tl
      {
        \cs_set_eq:NN \footnote \use_none:n
        \cs_set_eq:NN \label \use_none:n
        \tl_set:Ne \l_tmpa_tl { \seq_item:Nn \l_dbf_groups_seq { \l_dbf_group_tl } }
        \nointerlineskip
        \box_move_left:nn { \l_dbf_table_shift_dim }
          {
            \hbox:n
              {
                \dbf_artifact:n
                  {
                    \normalfont \normalsize \color { dbf-text }
                    \hbox_set:Nn \l_tmpa_box { \bfseries \l_tmpa_tl }
                    \hbox_set:Nn \l_tmpb_box { ~ ( \dbfdoccontinuedname ) }
                    \copy \@arstrutbox
                    \box_use:N \l_tmpa_box
                    \dim_compare:nNnF { \box_wd:N \l_tmpa_box + \box_wd:N \l_tmpb_box } > \linewidth
                      { \box_use:N \l_tmpb_box }
                  }
              }
          }
        \nobreak
      }
  }
% Goes to the next page unless there is room for what follows. The heading or the lines before it go
% along: a space that is a little too large for the page makes TeX look for the last good place for a
% break. But a page that would be less than half full keeps its last lines.
\cs_new_protected:Npn \dbf_need_space:n #1
  {
    \nobreak
    \dim_set:Nn \l_tmpa_dim { \dim_min:nn { \pagegoal } { \vsize } - \pagetotal }
    \dim_compare:nNnT \l_tmpa_dim < {#1}
      {
        \bool_lazy_any:nTF
          {
            { \legacy_if_p:n { @nobreak } }
            { \dim_compare_p:nNn { \dbf_last_place: } > { .5\pagegoal } }
            { \dim_compare_p:nNn { \dbf_last_place: } = { 0pt } }
          }
          {
            \bool_lazy_and:nnT   % nothing stands on the page but a float
              { \dim_compare_p:nNn \pagegoal = \maxdimen } { ! \tl_if_empty_p:N \@toplist }
              { \vbox:n { } }
            \skip_vertical:n { \l_tmpa_dim + .05pt }
            \penalty 9999 \scan_stop:
            \skip_vertical:n { -\l_tmpa_dim - .05pt }
          }
          { \newpage }
        \tl_if_empty:NF \@toplist { \dbf_need_space:n {#1} }   % a float has taken room on the next page
      }
  }

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 12  Boxes and lists of the design system
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

\box_new:N \l_dbf_content_box

% The text in boxes starts where the text of a list starts.
\cs_new:Npn \dbf_inner_edge: { 1.4\l_dbf_base_dim }

% Collects paragraphs in a box that no page break divides.
\cs_new_protected:Npn \dbf_box_begin:n #1 % width
  {
    \par
    \vbox_set:Nw \l_dbf_content_box
      \dbf_box_paragraphs:n {#1}
  }
\cs_new_protected:Npn \dbf_box_end: { \par \vbox_set_end: }
% The space above a block. A page cannot end between a heading and the block below it, unless the two
% need more than a page.
\cs_new_protected:Npn \dbf_space_above:n #1 % height of the block
  {
    \par
    \bool_lazy_and:nnT
      { ! \mode_if_inner_p: }
      {
        \dim_compare_p:nNn
          { \pagetotal - \dbf_last_place: + \vsize - \pagegoal + \l_dbf_line_dim + #1 } > { \textheight }
      }
      { \penalty 0 \scan_stop: }
    \addvspace { \l_dbf_line_dim }
  }
\cs_new:Npn \dbf_last_place: { \lua_now:n { tex.sprint(dbf.last_place()) } sp }
% The space above a block that belongs to the sentence before it: no page break divides these two
% either. Another block ends with space; between two blocks a page may end.
\cs_new_protected:Npn \dbf_space_after_text:n #1 % height of the block
  {
    \par
    \dim_compare:nNnT \lastskip = { 0pt } { \nobreak }
    \dbf_space_above:n {#1}
  }
% The space below a block. With the space between two paragraphs, it looks nearly like the space above:
% a block is a little closer to the text that leads to it. The next line of text always has the same
% distance from the block, however high its letters are.
\cs_new_protected:Npn \dbf_space_below:n #1
  {
    \par
    \addvspace {#1}
    \prevdepth = .33\l_dbf_line_dim
  }
% Puts a finished box on the page without the space that TeX adds between lines. In a list it stands
% below the text of the item.
\msg_new:nnnn { dbfdoc } { too-tall }
  { A~box~is~taller~than~the~page. }
  { No~page~break~divides~notices,~listings~and~other~boxes.~Make~two~of~this~one. }
\cs_new_protected:Npn \dbf_put_line:n #1
  {
    \par
    \nointerlineskip
    \hbox_set_to_wd:Nnn \l_tmpa_box { \linewidth } { #1 \hss }
    \dbf_check_height:N \l_tmpa_box
    \box_move_right:nn { \@totalleftmargin } { \box_use_drop:N \l_tmpa_box }
  }
\cs_new_protected:Npn \dbf_check_height:N #1
  { \dim_compare:nNnT { \box_ht_plus_dp:N #1 } > { \textheight } { \msg_error:nn { dbfdoc } { too-tall } } }

% --- Notices

% \begin{notice}[type=info, title={…}] … \end{notice}
% error, warning, info, success; important is the voice of the association.
\tl_new:N \l_dbf_notice_type_tl
\tl_new:N \l_dbf_notice_title_tl
\keys_define:nn { dbfdoc / notice }
  {
    type .choices:nn = { error , warning , info , success , important }
      { \tl_set_eq:NN \l_dbf_notice_type_tl \l_keys_choice_tl } ,
    title .tl_set:N = \l_dbf_notice_title_tl ,
  }
\NewDocumentEnvironment { notice } { O{} }
  {
    \par
    \tl_set:Nn \l_dbf_notice_type_tl { info }
    \tl_clear:N \l_dbf_notice_title_tl
    \keys_set:nn { dbfdoc / notice } {#1}
    \tag_struct_begin:n { tag = Div }
    \dbf_box_begin:n { \linewidth - \dbf_inner_edge: * 2 }
      \group_begin:
        \dbf_kicker_font:
        \noindent
        \dbf_artifact:n
          {
            { \color { dbf-\l_dbf_notice_type_tl }
            \raisebox { -.4em } [ .72em ] [ 0pt ]
              { \dbf_asset:nn { width = \dbf_token:n { icon.scale.status } em } { icons/status-\l_dbf_notice_type_tl } } }
            \hskip .5em
          }
        \exp_args:Ne \dbf_caps:n { \use:c { dbfdoc \l_dbf_notice_type_tl name } }
        \par
      \group_end:
      \nobreak
      \tl_if_empty:NF \l_dbf_notice_title_tl
        {
          \group_begin:
            \bfseries
            \dbf_balance:eV { \hsize } \l_dbf_notice_title_tl
            \dbf_heading_paragraph:n { \hsize - \l_dbf_balanced_dim }
            \vskip .5\l_dbf_line_dim
            \noindent \l_dbf_notice_title_tl \par
          \group_end:
          \nobreak \vskip -.25\l_dbf_line_dim
        }
      \ignorespaces
  }
  {
    \dbf_box_end:
    \dbf_space_above:n { \box_ht_plus_dp:N \l_dbf_content_box + 1.8\l_dbf_line_dim }
    \dbf_put_line:n
      {
        \dbf_box_background:nn { dbf-\l_dbf_notice_type_tl -surface } { dbf-\l_dbf_notice_type_tl }
        \hskip \dbf_inner_edge: \scan_stop:
        \box_use_drop:N \l_dbf_content_box
      }
    \tag_struct_end:
    \dbf_space_below:n { .75\l_dbf_line_dim }
  }
% A surface with a bar on its left edge, as large as the content box and its padding.
\cs_new_protected:Npn \dbf_box_background:nn #1#2 % colour of the surface, colour of the bar or nothing
  {
    \dim_set:Nn \l_tmpa_dim { \box_ht:N \l_dbf_content_box + .9\l_dbf_line_dim }
    \dim_set:Nn \l_tmpb_dim { \box_dp:N \l_dbf_content_box + .9\l_dbf_line_dim }
    \dbf_artifact:n
      {
        \hbox_to_zero:n
          { \color {#1} \vrule width \linewidth height \l_tmpa_dim depth \l_tmpb_dim \hss }
        \tl_if_blank:nF {#2}
          {
            \hbox_to_zero:n
              { \color {#2} \vrule width .25\l_dbf_base_dim height \l_tmpa_dim depth \l_tmpb_dim \hss }
          }
      }
  }

% --- Code

% Listings stand on a pale surface; `verbatim` gets it by itself.
\AddToHook { env/verbatim/before }
  {
    \par
    \group_begin:
    \dbf_box_begin:n { \linewidth - \dbf_inner_edge: * 2 }
    \dbf_listing_begin:
  }
\AddToHook { env/verbatim/after }
  {
    \dbf_box_end:
    \dbf_trim_listing:N \l_dbf_content_box
    \dbf_space_after_text:n { \box_ht_plus_dp:N \l_dbf_content_box + 1.8\l_dbf_line_dim }
    \dbf_put_line:n
      {
        \dbf_box_background:nn { dbf-surface-code } { }
        \hskip \dbf_inner_edge: \scan_stop:
        \box_use_drop:N \l_dbf_content_box
      }
    \group_end:
    \dbf_space_below:n { .75\l_dbf_line_dim }
  }

% --- Quotations

% \begin{pullquote}{who said it, where} … \end{pullquote}: the words of a real person or a real
% text, in large type. As at the foot of the speech bubble in the logo, the line runs on to the one
% who speaks. For longer quotations in the size of the text there is `quote`.
\tl_new:N \l_dbf_speaker_tl
\NewDocumentEnvironment { pullquote } { m }
  {
    \par
    \tl_if_blank:nT {#1} { \msg_error:nn { dbf } { quote-source } }
    \tl_set:Nn \l_dbf_speaker_tl {#1}
    \tag_struct_begin:n { tag = Div }
    \tag_struct_begin:n { tag = BlockQuote }
    \dbf_box_begin:n { \linewidth - \dbf_inner_edge: }
      \normalfont \bfseries \color { dbf-heading }
      \dbf_size:n { quotation }
      \dbf_align_lines:
      \hyphenpenalty = 10000 \scan_stop:
      \ignorespaces
  }
  {
    \par
    \tag_struct_end:
    \nobreak
    \vskip .25\l_dbf_line_dim
    \normalfont \small \color { dbf-text }
    \l_dbf_speaker_tl
    \dbf_box_end:
    \dbf_space_above:n { \box_ht_plus_dp:N \l_dbf_content_box }
    \dbf_put_line:n
      {
        \dbf_artifact:n
          {
            \color { dbf-ornament }
            \vrule width .25\l_dbf_base_dim height \box_ht:N \l_dbf_content_box depth \box_dp:N \l_dbf_content_box
          }
        \hskip \dim_eval:n { \dbf_inner_edge: - .25\l_dbf_base_dim } \scan_stop:
        \box_use_drop:N \l_dbf_content_box
      }
    \tag_struct_end:
    \dbf_space_below:n { .75\l_dbf_line_dim }
  }

% --- Key figures

% \begin{keyfigures} \keyfigure{7,8 Mio.}{what it counts}{Quelle: …} … \end{keyfigures}
% Two or three figures stand in a row, four in two rows. Numbers, labels and sources line up, but
% in the structure every figure keeps its three parts together.
\int_new:N \l_dbf_figures_int
\int_new:N \l_dbf_figures_per_row_int
\int_new:N \l_dbf_figure_int
\dim_new:N \l_dbf_figure_width_dim
\seq_new:N \l_dbf_figures_seq
\msg_new:nnn { dbfdoc } { key-figures }
  { Up~to~four~key~figures~belong~together,~not~#1.~Take~a~table~for~more. }
\NewDocumentCommand \keyfigure { m m m }
  {
    \tl_if_blank:nT {#3} { \msg_error:nnn { dbf } { key-figure-source } {#1} }
    \seq_put_right:Nn \l_dbf_figures_seq { {#1} {#2} {#3} }
  }
\NewDocumentEnvironment { keyfigures } { }
  { \par \seq_clear:N \l_dbf_figures_seq \ignorespaces }
  {
    \par
    \int_set:Nn \l_dbf_figures_int { \seq_count:N \l_dbf_figures_seq }
    \int_compare:nNnT \l_dbf_figures_int > 4
      { \msg_error:nne { dbfdoc } { key-figures } { \int_use:N \l_dbf_figures_int } }
    \int_set:Nn \l_dbf_figures_per_row_int
      {
        \int_compare:nNnTF \l_dbf_figures_int = 3
          { \str_if_eq:VnTF \l_dbf_edition_tl { normal } { 3 } { 1 } } { 2 }
      }
    \dim_set:Nn \l_dbf_figure_width_dim
      {
        ( \linewidth - 2\l_dbf_base_dim * ( \l_dbf_figures_per_row_int - 1 ) )
        / \l_dbf_figures_per_row_int
      }
    \tl_set:Ne \l_dbf_figure_size_tl { \dbf_token:n { ratio.figure } }
    \seq_map_inline:Nn \l_dbf_figures_seq { \dbf_key_figure_size:nnn ##1 }
    \addvspace { 1.5\l_dbf_line_dim }
    \tag_struct_begin:n { tag = L }
    \int_zero:N \l_dbf_figure_int
    \seq_map_inline:Nn \l_dbf_figures_seq
      {
        \int_incr:N \l_dbf_figure_int
        \dbf_key_figure:nnnn { \int_mod:nn { \l_dbf_figure_int - 1 } { \l_dbf_figures_per_row_int } } ##1
        \bool_lazy_or:nnT
          { \int_compare_p:nNn { \int_mod:nn { \l_dbf_figure_int } { \l_dbf_figures_per_row_int } } = 0 }
          { \int_compare_p:nNn \l_dbf_figure_int = \l_dbf_figures_int }
          { \dbf_key_figure_row: }
      }
    \tag_struct_end:
    \dbf_space_below:n { 1.25\l_dbf_line_dim }
  }
% One size for all numbers, in which each of them fits on one line.
\tl_new:N \l_dbf_figure_size_tl
\cs_new_protected:Npn \dbf_key_figure_font:
  {
    \dbfheadingfont \color { dbf-heading }
    \addfontfeatures { Numbers = Monospaced }
    \dbf_size:Vn \l_dbf_figure_size_tl { 1 }
    \dbf_align_lines:
  }
\cs_new_protected:Npn \dbf_key_figure_size:nnn #1#2#3 % number, label, source
  {
    \SuspendTagging { \dbf_key_figure_size:nnn }
    \hbox_set:Nn \l_tmpa_box { \dbf_key_figure_font: #1 }
    \ResumeTagging { \dbf_key_figure_size:nnn }
    \dim_compare:nNnT { \box_wd:N \l_tmpa_box } > \l_dbf_figure_width_dim
      {
        \tl_set:Ne \l_dbf_figure_size_tl
          {
            \fp_eval:n
              {
                trunc ( \l_dbf_figure_size_tl * \dim_to_fp:n { \l_dbf_figure_width_dim }
                  / \dim_to_fp:n { \box_wd:N \l_tmpa_box } , 2 )
              }
          }
      }
  }
\cs_new_protected:Npn \dbf_key_figure:nnnn #1#2#3#4 % place in the row, number, label, source
  {
    \tag_struct_begin:n { tag = LI }
    \tag_struct_begin:n { tag = LBody }
    \dbf_key_figure_part:nnn { value } {#1}
      {
        \dbf_key_figure_font:
        \noindent #2 \par
        \nobreak
        \vskip .5\l_dbf_line_dim
        \dbf_steps_stripe:
      }
    \dbf_key_figure_part:nnn { label } {#1} { \hyphenpenalty = 1000 \scan_stop: #3 }
    \dbf_key_figure_part:nnn { source } {#1} { \small \color { dbf-text-muted } #4 }
    \tag_struct_end:
    \tag_struct_end:
  }
\cs_new_protected:Npn \dbf_key_figure_part:nnn #1#2#3 % part, place, material
  {
    \box_if_exist:cF { l_dbf_figure_#1_\int_eval:n {#2} _box }
      { \box_new:c { l_dbf_figure_#1_\int_eval:n {#2} _box } }
    \vbox_set_top:cn { l_dbf_figure_#1_\int_eval:n {#2} _box }
      { \dbf_box_paragraphs:n { \l_dbf_figure_width_dim } #3 \par }
  }
% The way from blue to yellow, in four clear steps.
\cs_new_protected:Npn \dbf_steps_stripe:
  {
    \nointerlineskip
    \dbf_artifact:n
      {
        \hbox:n
          {
            \dim_set:Nn \l_tmpa_dim { 1.3333\l_dbf_base_dim }
            \dim_set:Nn \l_tmpb_dim { .4444\l_dbf_base_dim }
            \hbox:n { \color { dbf-brand-blue } \dbf_stripe:nn { \l_tmpa_dim } { \l_tmpb_dim } }
            \clist_map_inline:nn { dbf-blue-500 , dbf-blue-300 , dbf-brand-yellow }
              { { \color {##1} \vrule width \l_tmpa_dim height \l_tmpb_dim } }
          }
      }
  }
\cs_new_protected:Npn \dbf_key_figure_row:
  {
    \clist_map_inline:nn { value , label , source }
      {
        \str_if_eq:nnF {##1} { value } { \nobreak \vskip .5\l_dbf_line_dim }
        \dbf_put_line:n
          {
            \int_step_inline:nnn { 0 } { \l_dbf_figures_per_row_int - 1 }
              {
                \box_if_exist:cT { l_dbf_figure_##1_####1_box }
                  {
                    \hbox_to_wd:nn { \l_dbf_figure_width_dim }
                      { \box_use_drop:c { l_dbf_figure_##1_####1_box } \hss }
                  }
                \int_compare:nNnT {####1} < { \l_dbf_figures_per_row_int - 1 } { \hskip 2\l_dbf_base_dim }
              }
          }
      }
    \int_compare:nNnT \l_dbf_figure_int < \l_dbf_figures_int
      {
        \str_if_eq:VnT \l_dbf_edition_tl { normal } { \nobreak }   % in larger type, a page may end here
        \vskip 1.5\l_dbf_line_dim
      }
  }

% --- Steps

% \begin{steps} \step{Title} text … \end{steps}: real steps, one after the other. The list is an
% `enumerate` with large numbers.
\NewDocumentEnvironment { steps } { }
  {
    % The settings of this list, on whatever level it stands; lists in it have the usual ones.
    \cs_set_protected:cpn { @list \int_to_roman:n { \@listdepth + 1 } }
      {
        \dim_set:Nn \l_dbf_label_column_dim { -\maxdimen }   % the column has the same width in every list
        \dbf_list_spacing:n { 3.5\l_dbf_base_dim }
        \skip_set:Nn \parsep { .5\l_dbf_line_dim }
        \skip_set:Nn \itemsep { .5\l_dbf_line_dim }
        \skip_set:Nn \topsep { .5\l_dbf_line_dim }   % the first number is as large as the others
      }
    % The label fills its whole column, so that all numbers start at the left edge of the text.
    \cs_set_nopar:cpn { labelenum \int_to_roman:n { \@enumdepth + 1 } }
      {
        \hbox_to_wd:nn { \labelwidth }
          {
            \dbfheadingfont \color { dbf-ornament-text } \dbf_size:n { h2 }
            \arabic { enum \int_to_roman:n { \@enumdepth } }
            \hfil
          }
      }
    \legacy_if:nT { @nobreak } { \vskip .5\l_dbf_line_dim }   % the large number keeps away from a heading
    \begin { enumerate }
    \skip_zero:N \topsep   % the blocks in the steps have the same distances as elsewhere
    \int_set:Nn \l_dbf_item_int { 2 }   % a step is large enough to stand alone
  }
  { \end { enumerate } }
\NewDocumentCommand \step { m }
  {
    \item
    {
      \normalfont \bfseries \color { dbf-heading } \dbf_size:n { lead }
      \mode_leave_vertical:
      \MakeLinkTarget [ step ] { }   % so \autoref says "step 2", not "item 2"
      #1 \par
    }
    \nobreak
    \vskip -.25\l_dbf_line_dim
    \ignorespaces
  }

% --- Entries

% \begin{entries} \entry{Term}{Description} … \end{entries}: a glossary or contacts, divided by
% hairlines. The terms stand in a column of their own. PDF 2.0 wants to know that the labels of the
% list are terms and no numbers; PDF 1.7 has no word for that.
\dim_new:N \l_dbf_term_width_dim
\tl_new:N \l_dbf_entries_tag_tl
\tl_set:Ne \l_dbf_entries_tag_tl
  { tag = L \pdf_version_compare:NnF < { 2.0 } { , attribute-class = description } }
\msg_new:nnn { dbfdoc } { entries }
  { The~environment~entries~contains~text~outside~the~braces~of~\token_to_str:N \entry. }
\NewDocumentEnvironment { entries }
  { O { \str_if_eq:VnTF \l_dbf_edition_tl { normal } { .3 } { .36 } \linewidth } }
  {
    \dbf_space_after_text:n { 0pt }
    \dim_set:Nn \l_dbf_term_width_dim {#1}
    \exp_args:NV \tag_struct_begin:n \l_dbf_entries_tag_tl
    \everypar { \msg_error:nn { dbfdoc } { entries } }   % a list has room for its items only
    \dbf_entry_line:
    \nobreak
    \ignorespaces
  }
  { \tag_struct_end: \dbf_space_below:n { .75\l_dbf_line_dim } }
\cs_new_protected:Npn \dbf_entry_line:
  {
    \dbf_put_line:n
      { \dbf_artifact:n { \color { dbf-border } \vrule width \linewidth height .5bp depth 0pt } }
  }
\NewDocumentCommand \entry { m +m }
  {
    \vskip .3\l_dbf_line_dim
    \tag_struct_begin:n { tag = LI }
    \tag_struct_begin:n { tag = Lbl }
    \vbox_set_top:Nn \l_tmpa_box
      {
        \dbf_box_paragraphs:n { \l_dbf_term_width_dim - \l_dbf_base_dim }
        \tagpdfparaOff
        \noindent \tag_mc_begin:n { } { \bfseries \strut #1 \strut } \tag_mc_end: \par
      }
    \tag_struct_end:
    \tag_struct_begin:n { tag = LBody }
    \vbox_set_top:Nn \l_tmpb_box
      { \dbf_box_paragraphs:n { \linewidth - \l_dbf_term_width_dim } \strut #2 \strut \par }
    \tag_struct_end:
    \tag_struct_end:
    \dbf_put_line:n
      { \hbox_to_wd:nn { \l_dbf_term_width_dim } { \box_use_drop:N \l_tmpa_box \hss } \box_use_drop:N \l_tmpb_box }
    \nobreak
    \vskip .3\l_dbf_line_dim
    \nobreak
    \dbf_entry_line:
    \penalty 0 \scan_stop:
    \ignorespaces
  }

% --- Bar charts

% \begin{barchart}[caption={…}, source={…}, max=14]{Column of the names}{Column of the values}
%   \chartbar{Anthrazit}{13,2}
% \end{barchart}
%
% For the eye the chart is a figure, and it counts as one. For screen readers it is a table: names and
% values are text, and the bars beside them are decoration. So it needs no alternative text, and
% nobody has to guess values from the length of a bar. All bars start at zero. A bar as long as the
% column stands for `max`, or else for the largest value.
\fp_new:N \l_dbf_chart_max_fp
\fp_new:N \l_dbf_chart_largest_fp
\keys_define:nn { dbfdoc / chart }
  {
    caption .tl_set:N = \l_dbf_caption_tl ,
    short .tl_set:N = \l_dbf_short_tl ,
    source .tl_set:N = \l_dbf_source_tl ,
    label .tl_set:N = \l_dbf_label_tl ,
    max .fp_set:N = \l_dbf_chart_max_fp ,
    place .tl_set:N = \l_dbf_place_tl ,
    here .meta:n = { place = here } ,
    here .value_forbidden:n = true ,
  }
\dim_new:N \l_dbf_chart_name_dim    % the width of the longest name
\dim_new:N \l_dbf_chart_value_dim   % and of the widest value
\NewDocumentCommand \chartbar { O{dbf-chart-1} m m }
  {
    \dbf_chart_number:n {#3}
    \exp_args:NnV \regex_match:nnTF { \A [0-9] } \l_dbf_chart_number_tl
      {
        \fp_set:Nn \l_dbf_chart_largest_fp { max ( \l_dbf_chart_largest_fp , \l_dbf_chart_number_tl ) }
        \dbf_chart_measure:Nn \l_dbf_chart_name_dim { \dbf_strong:n {#2} }
        \dbf_chart_measure:Nn \l_dbf_chart_value_dim { \dbf_equal_figures: #3 }
        \seq_put_right:Nn \l_dbf_rows_seq
          { #2 & \dbf_chart_value:n { \dbf_equal_figures: #3 } \dbf_chart_bar:nn {#1} {#3} \\ }
      }
      { \msg_error:nnn { dbf } { chart-value } {#3} }
    \ignorespaces
  }
\cs_new_protected:Npn \dbf_chart_measure:Nn #1#2
  {
    \SuspendTagging { \dbf_chart_measure:Nn }
    \settowidth \l_tmpa_dim {#2}
    \ResumeTagging { \dbf_chart_measure:Nn }
    \dim_set:Nn #1 { \dim_max:nn {#1} { \l_tmpa_dim } }
  }
% Values and bars share a column: an empty cell for every bar would only be in the way of screen
% readers.
\cs_new_protected:Npn \dbf_chart_value:n #1
  {
    \mode_leave_vertical:
    \hbox_to_wd:nn { \l_dbf_chart_value_dim } { \hss #1 }
    \hskip 2\tabcolsep
  }
\NewDocumentEnvironment { barchart } { O{} m m }
  {
    \par
    \dbf_reset_keys:
    \fp_zero:N \l_dbf_chart_max_fp
    \fp_zero:N \l_dbf_chart_largest_fp
    \keys_set:nn { dbfdoc / chart } {#1}
    \dbf_check_label:
    \seq_clear:N \l_dbf_rows_seq
    \dim_zero:N \l_dbf_chart_name_dim
    \dim_zero:N \l_dbf_chart_value_dim
    \dbf_chart_measure:Nn \l_dbf_chart_value_dim { \dbf_strong:n {#3} }
    \tl_set:Nn \l_dbf_head_tl
      { \dbf_table_top: \dbf_strong:n {#2} & \dbf_chart_value:n { \dbf_strong:n {#3} } \\ }
    \ignorespaces
  }
  {
    \fp_compare:nNnT \l_dbf_chart_max_fp = { 0 }
      { \fp_set_eq:NN \l_dbf_chart_max_fp \l_dbf_chart_largest_fp }
    \bool_set_true:N \l_dbf_chart_bool
    \int_set:Nn \l_dbf_header_rows_int { 1 }
    \int_set:Nn \l_dbf_header_columns_int { 1 }
    \tl_set:Nn \l_dbf_columns_tl { @{} l X @{} }
    \dim_compare:nNnT \l_dbf_chart_name_dim > { .45\linewidth }   % long names take several lines
      { \tl_set:Nn \l_dbf_columns_tl { @{} > { \dbf_cell_paragraphs: } p { .45\linewidth } X @{} } }
    \tl_clear:N \l_dbf_body_tl
    \seq_map_indexed_inline:Nn \l_dbf_rows_seq
      {
        \tl_put_right:Nn \l_dbf_body_tl {##2}
        \int_compare:nNnTF {##1} < { \seq_count:N \l_dbf_rows_seq }
          {
            % The first and the last bar do not stand alone, just like the rows of a table.
            \tl_put_right:Ne \l_dbf_body_tl
              {
                \noalign
                  {
                    \penalty \int_eval:n
                      {
                        \int_compare:nNnT {##1} = 1 { 1 + }
                        \int_compare:nNnTF { ##1 + 1 } = { \seq_count:N \l_dbf_rows_seq } { 2 } { 0 }
                      }
                    \scan_stop:
                  }
              }
          }
          { \tl_put_right:Nn \l_dbf_body_tl { \noalign { \nobreak \kern .6\l_dbf_line_dim \nobreak } } }
      }
    \dbf_table_place:n { figure }
  }
\cs_new_protected:Npn \dbf_chart_bar:nn #1#2 % colour, value
  {
    \dbf_chart_number:n {#2}
    \fp_compare:nNnT \l_dbf_chart_max_fp > { 0 }
      {
        \mode_leave_vertical:
        \dbf_artifact:n
          {
            \color {#1}
            \vrule width \fp_eval:n { min ( 1 , \l_dbf_chart_number_tl / \l_dbf_chart_max_fp ) }
              \dimexpr \linewidth - \l_dbf_chart_value_dim - 2\tabcolsep \relax
              height .72em depth .08em
          }
      }
  }

% --- Signatures

% \begin{signatures} \signature[picture=…]{Name}{Function} … \end{signatures}: two in a row, with
% room to sign by hand or with a picture of the signature.
\keys_define:nn { dbfdoc / signature } { picture .tl_set:N = \l_dbf_picture_tl }
\NewDocumentEnvironment { signatures } { }
  {
    \dbf_space_after_text:n { 0pt }   % nobody signs an empty page
    \int_zero:N \l_dbf_figure_int
    \ignorespaces
  }
  {
    \int_if_odd:nT { \l_dbf_figure_int } { \dbf_signature_row: }
    \dbf_space_below:n { .75\l_dbf_line_dim }
  }
\NewDocumentCommand \signature { O{} m m }
  {
    \par
    \tl_clear:N \l_dbf_picture_tl
    \keys_set:nn { dbfdoc / signature } {#1}
    \int_incr:N \l_dbf_figure_int
    \int_if_odd:nTF { \l_dbf_figure_int }
      { \dbf_signature:Nnn \l_tmpa_box {#2} {#3} }
      { \dbf_signature:Nnn \l_tmpb_box {#2} {#3} \dbf_signature_row: }
    \ignorespaces
  }
\cs_new_protected:Npn \dbf_signature:Nnn #1#2#3 % box, name, function
  {
    \vbox_set_top:Nn #1
      {
        \dbf_box_paragraphs:n { .5\linewidth - \l_dbf_base_dim }
        \skip_zero:N \parskip
        \vbox_to_ht:nn { 3\l_dbf_line_dim }
          {
            \vss
            \tl_if_empty:NF \l_dbf_picture_tl
              {
                \use:e
                  {
                    \exp_not:N \includegraphics
                      [ alt = { \dbfdocsignaturename \c_space_tl \exp_not:n {#2} } , height = 2.5\l_dbf_line_dim ]
                      { \exp_not:V \l_dbf_picture_tl }
                  }
              }
          }
        \nointerlineskip
        \dbf_artifact:n { { \color { dbf-border-control } \hrule height .5bp } }
        \nointerlineskip
        \vskip .3\l_dbf_line_dim
        \strut { \bfseries #2 } \par
        { \small \color { dbf-text-muted } #3 \par }
      }
  }
\cs_new_protected:Npn \dbf_signature_row:
  {
    \dbf_put_line:n
      {
        \hbox_to_wd:nn { .5\linewidth + \l_dbf_base_dim } { \box_use_drop:N \l_tmpa_box \hss }
        \box_use_drop:N \l_tmpb_box
      }
    \vskip .5\l_dbf_line_dim
  }

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 13  Title page and other special pages
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


% What the title page shows beside the shared data.
\tl_new:N \g_dbf_doc_kicker_tl
\tl_new:N \g_dbf_doc_picture_tl
\tl_new:N \g_dbf_doc_alt_tl
\tl_new:N \g_dbf_doc_credit_tl
\clist_new:N \g_dbf_doc_details_clist
\keys_define:nn { dbf / info }
  {
    kicker .tl_gset:N = \g_dbf_doc_kicker_tl ,
    picture .tl_gset:N = \g_dbf_doc_picture_tl ,
    alt .tl_gset:N = \g_dbf_doc_alt_tl ,
    credit .tl_gset:N = \g_dbf_doc_credit_tl ,
    details .clist_gset:N = \g_dbf_doc_details_clist ,
  }
\AtBeginDocument
  {
    \tl_set_eq:NN \l_dbf_foot_tl \g_dbf_doc_short_tl
    \dbf_one_line:N \l_dbf_foot_tl
  }

\RenewDocumentCommand \maketitle { O{} }
  {
    \group_begin:
      \keys_set:nn { dbfdoc / maketitle } {#1}
      \use:c { dbf_title_ \l_dbf_title_style_tl : }
    \group_end:
  }
\keys_define:nn { dbfdoc / maketitle }
  {
    style .choices:nn = { white , navy , picture , official , compact }
      { \tl_set_eq:NN \l_dbf_title_style_tl \l_keys_choice_tl } ,
  }

% Kicker, title and subtitle in one box, author and date in another. Beside the logo, the association
% is not named a second time.
\bool_new:N \l_dbf_logo_bool
\box_new:N \g_dbf_logo_box
\int_new:N \l_dbf_title_lines_int
\int_set:Nn \l_dbf_title_lines_int { 4 }
\cs_new_protected:Npn \dbf_title_boxes:nnnnn #1#2#3#4#5 % width, sizes, stripe, colour of the title, colour of the text
  {
    \vbox_gset:Nn \g_dbf_heading_box
      {
        \dbf_box_paragraphs:n {#1}
        \skip_zero:N \parskip
        \tl_if_empty:NF \g_dbf_doc_kicker_tl
          {
            \group_begin:
              \dbf_kicker_font: \dbf_light_type: \color {#5}
              \noindent \dbf_kicker_stripe:n {#3}
              \exp_args:NV \dbf_caps:n \g_dbf_doc_kicker_tl
              \par
            \group_end:
            \vskip \l_dbf_line_dim
          }
        \group_begin:
          \tagpdfparaOff
          \dbfheadingfont \color {#4}
          \tl_set_eq:NN \l_dbf_title_tl \g_dbf_doc_title_tl
          \dbf_fit:nnnnV {#2} { \dbf_token:n { text.line-height.display } } { \hsize }
            { \l_dbf_title_lines_int } \l_dbf_title_tl
          \tag_struct_begin:n { tag = Title }
          \dbf_balance:eV { \hsize } \l_dbf_title_tl
          \dbf_heading_paragraph:n { \linewidth - \l_dbf_balanced_dim }
          \noindent \dbf_mc:n { \l_dbf_title_tl }
          \par
          \tag_struct_end:
        \group_end:
        \tl_if_empty:NF \g_dbf_doc_subtitle_tl
          {
            \vskip \l_dbf_line_dim
            \group_begin:
              \color {#5}
              \dbf_size:ee
                {
                  \fp_eval:n
                    { max ( \dbf_token:n { ratio.lead } , 18bp / \dim_to_fp:n { \l_dbf_base_dim } ) }
                }
                { 1.3 }
              \dbf_light_type:
              \hyphenpenalty = 10000 \exhyphenpenalty = 10000 \scan_stop:
              \dim_set:Nn \rightskip { \dim_max:nn { 0pt } { \hsize - 24em } } % short lines for a short text
              \skip_add:Nn \rightskip { 0pt plus 4em }
              \g_dbf_doc_subtitle_tl \par
            \group_end:
          }
      }
    \box_gset_dp:Nn \g_dbf_heading_box { 0pt }
  }
\cs_new_protected:Npn \dbf_title_author:nn #1#2 % width, colour
  {
    \vbox_gset:Nn \g_dbf_lead_box
      {
        \dbf_box_paragraphs:n {#1}
        \skip_zero:N \parskip
        \dbf_light_type:
        \color {#2}
        \bool_lazy_and:nnF
          { \l_dbf_logo_bool } { \tl_if_eq_p:NN \g_dbf_doc_author_tl \c_dbf_association_tl }
          { { \bfseries \g_dbf_doc_author_tl \par } }
        \g_dbf_doc_date_tl \par
      }
  }

% The files of the logo have a margin on all sides; the logo itself starts where the text starts.
\cs_new_protected:Npn \dbf_logo:nnn #1#2#3 % width with the margin, share of the margin on the left, file
  {
    \bool_set_true:N \l_dbf_logo_bool
    \hbox_gset:Nn \g_dbf_logo_box
      {
        \kern \fp_to_dim:n { -#2 * \dim_to_fp:n {#1} }
        \includegraphics
          [ alt = { \dbflogoname } , width = #1 ] { \c_dbf_folder_tl assets/logo/#3 }
      }
  }

% The title has its place. If it is so long that it would come too close to what stands below it, it moves up,
% as far as there is room.
\msg_new:nnnn { dbfdoc } { title-room }
  { The~title~page~is~too~full,~by~#1~mm. }
  { Shorten~the~title,~the~subtitle,~the~names~or~the~details. }
\cs_new_protected:Npn \dbf_title_room:n #1 % what is missing
  {
    \dim_compare:nNnT {#1} > { .5bp }
      { \msg_warning:nne { dbfdoc } { title-room } { \fp_eval:n { ceil ( \dim_to_decimal_in_mm:n {#1} ) } } }
  }
\dim_new:N \l_dbf_title_dim   % where kicker and title begin
\cs_new_protected:Npn \dbf_title_place:nnn #1#2#3 % its place, the highest one, where it has to end
  {
    \dim_set:Nn \l_dbf_title_dim { \dim_min:nn {#1} { #3 - \dbf_total_height:N \g_dbf_heading_box } }
    \dbf_title_room:n { #2 - \l_dbf_title_dim }
    \dim_set:Nn \l_dbf_title_dim { \dim_max:nn { \l_dbf_title_dim } {#2} }
  }
% The names and the date end at a lower edge.
\cs_new_protected:Npn \dbf_place_author:n #1 % lower edge
  {
    \dbf_place:nnn { 27mm }
      {
        \dim_max:nn { #1 - \dbf_total_height:N \g_dbf_lead_box }
          { \l_dbf_title_dim + \dbf_total_height:N \g_dbf_heading_box + \dbf_title_gap: }
      }
      { \box_use:N \g_dbf_lead_box }
  }

% white: the logo above, the title in the lower half.
\cs_new_protected:Npn \dbf_title_white:
  {
    \dbf_new_page:
    \thispagestyle { empty }
    \dbf_logo:nnn { 66mm } { .034 } { logo-stacked }
    \dbf_title_boxes:nnnnn { 156mm } { display , title , h1 , h1-small , h2 }
      { dbf-ornament } { dbf-heading } { dbf-text }
    \dbf_title_author:nn { 156mm } { dbf-text }
    \dbf_title_place:nnn { 132mm } { 35mm + \dbf_total_height:N \g_dbf_logo_box }
      { 266mm - \dbf_total_height:N \g_dbf_lead_box - \dbf_title_gap: }
    \dbf_page:n
      {
        \dbf_place:nnn { 27mm } { 25mm } { \box_use:N \g_dbf_logo_box }
        \dbf_place:nnn { 27mm } { \l_dbf_title_dim } { \box_use:N \g_dbf_heading_box }
        \dbf_place_author:n { 266mm }
      }
    \clearpage
  }

% navy: an arc of the ring above the title. The ring comes from the logo, so the logo itself does
% not stand on the same page.
\cs_new_protected:Npn \dbf_title_navy:
  {
    \dbf_new_page:
    \thispagestyle { empty }
    \bool_set_true:N \l_dbf_dark_bool
    \dbf_title_boxes:nnnnn { 156mm } { display , title , h1 , h1-small , h2 }
      { dbf-emphasis-ornament } { dbf-emphasis-text } { dbf-emphasis-text }
    \dbf_title_author:nn { 156mm } { dbf-emphasis-text }
    \bool_set_false:N \l_dbf_dark_bool
    \dbf_navy_page:
    \dbf_title_place:nnn { 238mm - \dbf_total_height:N \g_dbf_heading_box } { 27mm }
      { 266mm - \dbf_total_height:N \g_dbf_lead_box - \dbf_title_gap: }
    \dbf_page:n
      {
        \dbf_place:nnn { 27mm } { \l_dbf_title_dim } { \box_use:N \g_dbf_heading_box }
        \dbf_place_author:n { 266mm }
      }
    \clearpage
  }

% picture: a picture above, the title below it on white, never on the picture. The names end before the logo.
\msg_new:nnnn { dbfdoc } { title-picture }
  { This~title~page~needs~a~picture~and~its~alternative~text. }
  { Set~picture~and~alt~with~\token_to_str:N \documentinfo . }
\cs_new_protected:Npn \dbf_title_picture:
  {
    \bool_lazy_or:nnTF { \tl_if_empty_p:N \g_dbf_doc_picture_tl } { \tl_if_empty_p:N \g_dbf_doc_alt_tl }
      { \msg_error:nn { dbfdoc } { title-picture } \dbf_title_white: }
      {
        \dbf_new_page:
        \thispagestyle { empty }
        \dbf_logo:nnn { 64mm } { .029 } { logo-wordmark }
        \int_set:Nn \l_dbf_title_lines_int { 3 }
        \dbf_title_boxes:nnnnn { 156mm } { title , h1 , h1-small , h2 }
          { dbf-ornament } { dbf-heading } { dbf-text }
        \dbf_title_author:nn { 90mm } { dbf-text }
        \dbf_credit_measure:nN { 156mm } \g_dbf_doc_credit_tl
        \dim_set:Nn \l_tmpa_dim   % from the picture to the title
          { \dim_max:nn { 18mm } { \dbf_total_height:N \g_dbf_credit_box + 8mm } }
        \dbf_title_place:nnn { 168mm } { 90mm + \l_tmpa_dim }
          {
            \dim_min:nn { 268mm - \dbf_total_height:N \g_dbf_lead_box } { 270mm - \dbf_total_height:N \g_dbf_logo_box }
            - \dbf_title_gap:
          }
        \dim_set:Nn \l_dbf_picture_end_dim { \l_dbf_title_dim - \l_tmpa_dim }
        \hbox_gset:Nn \g_dbf_picture_box
          {
            \dbf_cover_picture:nnVV
              { \l_dbf_page_width_dim + 2\l_dbf_overrun_dim } { \l_dbf_picture_end_dim + \l_dbf_overrun_dim }
              \g_dbf_doc_alt_tl \g_dbf_doc_picture_tl
          }
        \dbf_credit:nN { 156mm } \g_dbf_doc_credit_tl
        \dbf_page:n
          {
            \dbf_place:nnn { -\l_dbf_overrun_dim } { -\l_dbf_overrun_dim } { \box_use:N \g_dbf_picture_box }
            \dbf_place:nnn { 27mm } { \l_dbf_picture_end_dim } { \box_use:N \g_dbf_credit_box }
            \dbf_place:nnn { 27mm } { \l_dbf_title_dim } { \box_use:N \g_dbf_heading_box }
            \dbf_place_author:n { 268mm }
            \dbf_place:nnn { 122.7mm } { 270mm - \dbf_total_height:N \g_dbf_logo_box } { \box_use:N \g_dbf_logo_box }
          }
        \clearpage
      }
  }

% official: for statutes, minutes and other documents of record. The details stand in a list.
\cs_new_protected:Npn \dbf_title_official:
  {
    \dbf_new_page:
    \thispagestyle { empty }
    \dbf_logo:nnn { 76mm } { .029 } { logo-wordmark }
    \dbf_title_boxes:nnnnn { \l_dbf_measure_dim } { h1 , h1-small , h2 } { dbf-ornament } { dbf-heading } { dbf-text }
    \vbox_gset:Nn \g_dbf_lead_box
      {
        \dbf_box_paragraphs:n { \l_dbf_measure_dim }
        \clist_if_empty:NF \g_dbf_doc_details_clist
          {
            \begin { entries } [ .36\linewidth ]
              \keyval_parse:NNV \use_none:n \dbf_title_detail:nn \g_dbf_doc_details_clist
            \end { entries }
          }
      }
    \dbf_title_place:nnn { 99mm } { 37mm + \dbf_total_height:N \g_dbf_logo_box }
      { 270mm - \dbf_total_height:N \g_dbf_lead_box - 2.25\l_dbf_line_dim }
    \dbf_page:n
      {
        \dbf_place:nnn { \dbf_text_left: } { 27mm } { \box_use:N \g_dbf_logo_box }
        \dbf_place:nnn { \dbf_text_left: } { \l_dbf_title_dim } { \box_use:N \g_dbf_heading_box }
        \dbf_place:nnn { \dbf_text_left: }
          { \l_dbf_title_dim + \dbf_total_height:N \g_dbf_heading_box + 2.25\l_dbf_line_dim }
          { \box_use:N \g_dbf_lead_box }
      }
    \clearpage
  }
\cs_new_protected:Npn \dbf_title_detail:nn #1#2 { \entry {#1} {#2} }

% compact: the logo above the title and no page of its own; the text follows on the same page.
\cs_new_protected:Npn \dbf_title_compact:
  {
    \dbf_new_page:
    \thispagestyle { dbfopening }
    \dbf_logo:nnn { 56mm } { .029 } { logo-wordmark }
    \dbf_title_boxes:nnnnn { \linewidth } { h1 , h1-small , h2 } { dbf-ornament } { dbf-heading } { dbf-text }
    \dbf_title_author:nn { \linewidth } { dbf-text }
    \dbf_title_room:n
      {
        \dbf_total_height:N \g_dbf_logo_box + \dbf_total_height:N \g_dbf_heading_box
        + \dbf_total_height:N \g_dbf_lead_box + 4.75\l_dbf_line_dim - \textheight
      }
    \dbf_page_top:
    \nointerlineskip
    \box_use:N \g_dbf_logo_box
    \nobreak
    \vskip 3\l_dbf_line_dim
    \nointerlineskip
    \box_use:N \g_dbf_heading_box
    \nobreak
    \vskip 1.75\l_dbf_line_dim
    \nointerlineskip
    \box_use:N \g_dbf_lead_box
    \dbf_opening_end:n { 2\l_dbf_line_dim }
  }

% --- The imprint

% Small print at the foot of a page without head and foot, usually on the back of the title page.
% \begin{imprint} \item[Herausgeber] … \end{imprint}
\NewDocumentEnvironment { imprint } { }
  {
    \clearpage
    \thispagestyle { empty }
    \hbox { }
    \vfill
    \group_begin:
      \small
      \hyphenpenalty = 10000 \scan_stop:   % addresses and names stay whole
      \dim_set:Nn \l_dbf_term_width_dim
        { \str_if_eq:VnTF \l_dbf_edition_tl { normal } { \l_dbf_outer_dim - 20mm } { 0pt } }
      \cs_set_protected:Npn \@listi
        {
          \dbf_list_spacing:n { 0pt }
          \dim_set:Nn \labelsep { .75em }
          \dim_set:Nn \labelwidth { \dim_max:nn { 0pt } { \l_dbf_term_width_dim - \labelsep } }
          \dim_compare:nNnT \l_dbf_term_width_dim = { 0pt } { \dim_set_eq:NN \itemindent \labelsep }
          \skip_set:Nn \parsep { .4\l_dbf_line_dim }
        }
      \begin { description }
  }
  {
      \end { description }
    \group_end:
    \clearpage
  }

% --- Leichte Sprache inside another document

% \begin{easylanguage} … \end{easylanguage}: larger text without hyphens, in lines of at most 24 em.
% Leichte Sprache follows rules of its own, and people with learning difficulties check every text.
\NewDocumentEnvironment { easylanguage } { }
  {
    \par
    \dim_set:Nn \l_dbf_base_dim
      { \dim_max:nn { \l_dbf_base_dim } { \dbf_token:n { print.size.easy-language } } }
    \dim_set:Nn \l_dbf_line_dim { 1.5\l_dbf_base_dim }
    \bool_if:NT \l_dbf_serif_bool
      {
        \cs_set_eq:NN \familydefault \sfdefault
        \cs_set_eq:NN \dbfheadingfont \dbf_sans_heading_font:
      }
    \normalfont \normalsize
    \dbf_paragraphs:
    \@listi
    \dim_set:Nn \leftmargini { 1.4\l_dbf_base_dim }
    \skip_add:Nn \rightskip { \dim_max:nn { 0pt } { \linewidth - 24\l_dbf_base_dim } }
    \hyphenationmin = 1000 \scan_stop:
    \ignorespaces
  }
  { \par \addvspace { .25\l_dbf_line_dim } }

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 14  Names in two languages
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

\addto \captionsngerman
  {
    \cs_set_nopar:Npn \contentsname { Inhalt }
    \cs_set_nopar:Npn \listfigurename { Abbildungen }
    \cs_set_nopar:Npn \listtablename { Tabellen }
    \cs_set_nopar:Npn \bibname { Quellen }
    \cs_set_nopar:Npn \dbfdocerrorname { Fehler }
    \cs_set_nopar:Npn \dbfdocwarningname { Achtung }
    \cs_set_nopar:Npn \dbfdocinfoname { Hinweis }
    \cs_set_nopar:Npn \dbfdocsuccessname { Erledigt }
    \cs_set_nopar:Npn \dbfdocimportantname { Wichtig }
    \cs_set_nopar:Npn \dbfdocsignaturename { Unterschrift~von }
    \cs_set_nopar:Npn \dbfdocstepname { Schritt }
    \cs_set_nopar:Npn \dbfdoccontinuedname { Fortsetzung }
    \cs_set_nopar:Npn \dbfdocopeningquotename { „ }
    \cs_set_nopar:Npn \dbfdocclosingquotename { “ }
  }
\exp_args:Nc \addto { captions \g_dbf_english_tl }
  {
    \cs_set_nopar:Npn \listfigurename { Figures }
    \cs_set_nopar:Npn \listtablename { Tables }
    \cs_set_nopar:Npn \bibname { Sources }
    \cs_set_nopar:Npn \dbfdocerrorname { Error }
    \cs_set_nopar:Npn \dbfdocwarningname { Warning }
    \cs_set_nopar:Npn \dbfdocinfoname { Note }
    \cs_set_nopar:Npn \dbfdocsuccessname { Done }
    \cs_set_nopar:Npn \dbfdocimportantname { Important }
    \cs_set_nopar:Npn \dbfdocsignaturename { Signature~of }
    \cs_set_nopar:Npn \dbfdocstepname { Step }
    \cs_set_nopar:Npn \dbfdoccontinuedname { continued }
    \cs_set_nopar:Npn \dbfdocopeningquotename { “ }
    \cs_set_nopar:Npn \dbfdocclosingquotename { ” }
  }
% In English, hyperref writes "Figure 1", but "chapter 1". Here all names have a capital letter. The
% lower headings have no number to show their level, so a simple word is enough for them.
\exp_args:Nc \addto { extras \g_dbf_english_tl }
  {
    \cs_set_nopar:Npn \chapterautorefname { Chapter }
    \cs_set_nopar:Npn \sectionautorefname { Section }
    \cs_set_nopar:Npn \subsectionautorefname { Subsection }
    \cs_set_nopar:Npn \subsubsectionautorefname { Section }
    \cs_set_nopar:Npn \paragraphautorefname { Paragraph }
    \cs_set_nopar:Npn \subparagraphautorefname { Paragraph }
    \cs_set_nopar:Npn \itemautorefname { Item }
  }
\addto \extrasngerman
  {
    \cs_set_nopar:Npn \subsubsectionautorefname { Abschnitt }
    \cs_set_nopar:Npn \subparagraphautorefname { Absatz }
  }
% The words for \autoref to an item of a list or to a step. The star is part of the names that hyperref
% gives to these targets.
\clist_map_inline:nn { enumi , enumii , enumiii , enumiv }
  { \cs_new_nopar:cpn { #1*autorefname } { \itemautorefname } }
\cs_new_nopar:cpn { step*autorefname } { \dbfdocstepname }

% The number of a heading in the contents.
\text_declare_purify_equivalent:Nn \dbfdocquoted { \dbf_quoted:n }
\cs_new:Npn \dbf_plain_number:n #1 { #1 ~ }
\text_declare_purify_equivalent:Nn \numberline { \dbf_plain_number:n }
% The tagging code for the contents changes this rule in a group; without a rule of our own, an empty
% one would be left behind, and the space after the number would be lost.
\text_declare_expand_equivalent:Nn \numberline { \exp_not:n { \numberline } }

% For the print shop, links take the colour of the text.
\bool_if:NT \l_dbf_print_bool
  { \hypersetup { linkcolor = dbf-text , urlcolor = dbf-text , citecolor = dbf-text , filecolor = dbf-text } }

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 15  Inks for the print shop
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% With print=cmyk, the file follows PDF/X-4 (ISO 15930-7), the standard for files that go to a print
% shop: colours are inks (CMYK) or have a profile, and the file says which press it is made for. The
% inks come from dbfdoc-cmyk.lua. The standard allows neither links nor files inside the file, so a
% link is only text here; the tags stay.
\msg_new:nnnn { dbfdoc } { profile-missing }
  { The~colour~profile~"#1"~was~not~found. }
  {
    Put~the~file~into~the~folder~of~the~document.~You~get~it~from~the~print~shop~or~from~www.eci.org.\\
    FOGRA39L_coated.icc~is~part~of~the~package~colorprofiles~of~TeX~Live~and~MiKTeX.
  }
\msg_new:nnnn { dbfdoc } { profile-kind }
  { This~class~cannot~read~the~colour~profile~"#1". }
  { It~needs~an~ICC~profile~of~version~2~for~cyan,~magenta,~yellow~and~black. }
\msg_new:nnnn { dbfdoc } { cmyk-version }
  { The~option~print=cmyk~does~not~work~with~PDF~2.0. }
  { Write~pdfversion=1.7,~pdfstandard=ua-1~into~\token_to_str:N \DocumentMetadata . }

\msg_new:nnnn { dbfdoc } { profile-without-inks }
  { The~option~print-profile~needs~print=cmyk. }
  { With~print~alone,~the~colours~stay~red,~green~and~blue. }
\msg_new:nnnn { dbfdoc } { inks }
  { "#1"~does~not~name~four~inks. }
  { Write~four~numbers~from~0~to~100:~cyan,~magenta,~yellow,~black,~for~example~88,50,0,0. }

% Sets the inks for a colour, in percent: \dbfdocprintcolor{dbf-ornament}{88,50,0,0}
\regex_const:Nn \c_dbf_inks_regex { \A (\s* (100|\d\d?(\.\d+)?) \s* ,){3} \s* (100|\d\d?(\.\d+)?) \s* \Z }
\NewDocumentCommand \dbfdocprintcolor { m m }
  {
    \regex_match:NnTF \c_dbf_inks_regex {#2}
      {
        \bool_if:NT \l_dbf_cmyk_bool
          {
            \extractcolorspec {#1} \l_tmpa_tl
            \exp_after:wN \convertcolorspec \l_tmpa_tl { rgb } \l_tmpa_tl
            \lua_now:e { dbf.cmyk.set_color ( \l_tmpa_tl , #2 ) }
          }
      }
      { \msg_error:nnn { dbfdoc } { inks } {#2} }
  }
\@onlypreamble \dbfdocprintcolor

% TikZ writes colours into the page by itself, and Lua cannot read what TeX has written there. So the
% commands that TikZ uses for this change the colours before they write them.
\cs_new_protected:Npn \dbf_tikz_code:n #1
  { \pgfsysprotocol@literal { \lua_now:e { dbf.cmyk.write_code ( "#1" ) } } }
\cs_new_protected:Npn \dbf_tikz_with_inks:
  {
    \cs_set_protected:Npn \pgfsys@color@rgb@stroke ##1##2##3 { \dbf_tikz_code:n { ##1 ~ ##2 ~ ##3 ~ RG } }
    \cs_set_protected:Npn \pgfsys@color@rgb@fill ##1##2##3 { \dbf_tikz_code:n { ##1 ~ ##2 ~ ##3 ~ rg } }
    \cs_set_protected:Npn \pgfsys@color@gray@stroke ##1 { \dbf_tikz_code:n { ##1 ~ G } }
    \cs_set_protected:Npn \pgfsys@color@gray@fill ##1 { \dbf_tikz_code:n { ##1 ~ g } }
    % A hatching gets its colour through a list of colour spaces.
    \cs_set_protected:Npn \pgfsys@setpatternuncolored ##1##2##3##4
      { \dbf_tikz_code:n { /pgfprgb ~ cs ~ ##2 ~ ##3 ~ ##4 ~ /pgfpat##1 ~ scn } }
    \AddToHook { enddocument/afterlastpage } [ dbfdoc/inks ]
      { \pdfmanagement_add:nnn { Page/Resources/ColorSpace } { pgfprgb } { [ /Pattern /DeviceCMYK ] } }
    % That list may be there only once. \dbf_print_with_inks: adds it to every part.
    \cs_set:Npn \pgf@sys@pdf@possible@resources
      {
        /Pattern ~ \pdf_object_ref:n { __pdf/Page/Resources/Pattern }
        /ExtGState ~ \pdf_object_ref:n { __pdf/Page/Resources/ExtGState }
      }
  }

\tl_new:N \l_dbf_profile_path_tl
\tl_new:N \l_dbf_profile_name_tl
\tl_new:N \l_dbf_condition_tl   % the printing condition, for example FOGRA39
\tl_new:N \l_dbf_srgb_path_tl
\cs_new_protected:Npn \dbf_print_with_inks:
  {
    \pdf_version_compare:NnF < { 2.0 } { \msg_fatal:nn { dbfdoc } { cmyk-version } }
    \dbf_load_lua:n { dbfdoc-cmyk.lua }
    \lua_now:e
      {
        dbf.cmyk.open_profile
          (
            "\lua_escape:e { \l_dbf_profile_tl }" ,
            "l_dbf_profile_path_tl" , "l_dbf_profile_name_tl" , "l_dbf_condition_tl"
          )
        dbf.cmyk.start ( "l_dbf_srgb_path_tl" )
      }
    \tl_if_empty:NT \l_dbf_profile_path_tl { \msg_fatal:nnV { dbfdoc } { profile-missing } \l_dbf_profile_tl }
    \tl_if_empty:NT \l_dbf_condition_tl { \msg_fatal:nnV { dbfdoc } { profile-kind } \l_dbf_profile_tl }
    % The design system names the inks for the colours of the logo, on coated paper.
    \str_if_eq:VnT \l_dbf_condition_tl { FOGRA39 }
      { \prop_map_inline:Nn \g_dbf_inks_prop { \lua_now:n { dbf.cmyk.set_brand_color ( "##1" , ##2 ) } } }

    % The standard builds on PDF 1.6. For the tags that is the same as 1.7, so the tagging code need not
    % complain. The number of the version is fixed as soon as the file has its first object.
    \msg_redirect_name:nnn { tag } { wrong-pdfversion } { none }
    \pdf_version_gset:n { 1.6 }
    \pdf_object_new:n { dbf/profile }
    \pdf_object_write:nne { dbf/profile } { fstream } { { /N ~ 4 } { \l_dbf_profile_path_tl } }
    \keys_set:nn { document / metadata } { pdfstandard = x-4 }
    \pdf_string_from_unicode:nVN { utf8/string } \l_dbf_profile_name_tl \l_tmpa_str
    \pdf_object_unnamed_write:ne { dict }
      {
        /Type /OutputIntent /S /GTS_PDFX /Info ~ \l_tmpa_str
        /OutputConditionIdentifier ~ ( \l_dbf_condition_tl )
        \str_if_eq:VnF \l_dbf_condition_tl { Custom } { /RegistryName ~ ( http://www.color.org ) }
        /DestOutputProfile ~ \pdf_object_ref:n { dbf/profile }
      }
    \pdfmanagement_add:nne { Catalog } { OutputIntents } { \pdf_object_ref_last: }
    % Photos stay red, green and blue. This says which red, green and blue: that of screens.
    \pdf_object_new:n { dbf/srgb }
    \pdf_object_write:nne { dbf/srgb } { fstream } { { /N ~ 3 } { \l_dbf_srgb_path_tl } }
    \pdfmanagement_add:nne { Page/Resources/ColorSpace } { DefaultRGB }
      { [ /ICCBased ~ \pdf_object_ref:n { dbf/srgb } ] }
    % Parts that are stored for later, such as a clipped picture, need the same list of colour spaces.
    \use:e
      {
        \tex_pdfvariable:D xformresources
          { /ColorSpace ~ \pdf_object_ref:n { __pdf/Page/Resources/ColorSpace } }
      }
    \AddToHook { package/pgfsys/after } [ dbfdoc/inks ] { \dbf_tikz_with_inks: }
    \AddToHook { env/tikzfadingfrompicture/begin } [ dbfdoc/inks ] { \lua_now:n { dbf.cmyk.in_mask = true } }
    \AddToHook { env/tikzfadingfrompicture/after } [ dbfdoc/inks ] { \lua_now:n { dbf.cmyk.in_mask = false } }

    \hypersetup { pdfstartpage = , pdfpagemode = UseNone , pdfversionid = 1 , pdfrendition = default }
    % The file keeps its data in two places, and both have to say the same.
    \pdfmeta_xmp_add:n { <pdf:Trapped>False</pdf:Trapped> }
    \AddToHook { enddocument/afterlastpage } [ dbfdoc/inks ] { \pdfmanagement_remove:nn { Info } { Keywords } }
    \tagpdfsetup { attach-css = false , math/setup = }
    \cs_set_protected:Npn \pdfannot_link_begin:nnw ##1##2
      { \mode_leave_vertical: \hook_use:n { pdfannot/link/##1/begin } }
    \cs_set_protected:Npn \pdfannot_link_end:n ##1 { \hook_use:n { pdfannot/link/##1/end } }
    \cs_set_protected:Npn \pdfannot_link:nnn ##1##2##3
      { \pdfannot_link_begin:nnw {##1} { } ##3 \pdfannot_link_end:n {##1} }
    \cs_set_protected:Npn \pdfannot_link_goto_begin:nw ##1 { \pdfannot_link_begin:nnw { GoTo } { } }
    \cs_set_protected:Npn \pdfannot_link_goto_end: { \pdfannot_link_end:n { GoTo } }
    \AddToHook { enddocument/afterlastpage } [ dbfdoc/inks ] { \lua_now:n { dbf.cmyk.log_colors() } }
  }
\bool_if:NTF \l_dbf_cmyk_bool
  { \dbf_print_with_inks: }
  {
    \str_if_eq:VnF \l_dbf_profile_tl { FOGRA39L_coated.icc }
      { \msg_warning:nn { dbfdoc } { profile-without-inks } }
  }
\endinput
