# LaTeX template of Digitale Barrierefreiheit e.V.

**Documents and talks with LaTeX** – in the [design system](https://design.digitale-barrierefreiheit.org/) of [Digitale Barrierefreiheit e.V.](https://digitale-barrierefreiheit.org/), and as PDF files that people can use with a screen reader (PDF/UA-1).

![Four pages of a document and four slides of a talk in dark blue, white and yellow, with pictures, a table, a chart and large numbers](sample/pictures/preview.png)

There are two classes: `dbfdoc` for annual reports, guides, statutes, minutes and leaflets, and `dbftalk` for presentations, in both looks of the design system: with the ring of the logo or, as a variant, line by line with its dots and stripes. Both classes tell you when something is missing that people need, for example the alternative text of a picture.

## Download

The [latest release](https://github.com/digitale-barrierefreiheit/tex/releases/latest) has these files:

| File | Content |
| --- | --- |
| [dbf-latex.zip](https://github.com/digitale-barrierefreiheit/tex/releases/latest/download/dbf-latex.zip) | the whole template, with samples and manuals |
| [handbuch.pdf](https://github.com/digitale-barrierefreiheit/tex/releases/latest/download/handbuch.pdf) | the manual in German |
| [manual.pdf](https://github.com/digitale-barrierefreiheit/tex/releases/latest/download/manual.pdf) | the manual in English |
| [musterdokument.pdf](https://github.com/digitale-barrierefreiheit/tex/releases/latest/download/musterdokument.pdf) | the sample document, with every element (in German) |
| [mustervortrag.pdf](https://github.com/digitale-barrierefreiheit/tex/releases/latest/download/mustervortrag.pdf) | the sample talk, with every layout (in German) |

The manual explains everything step by step, from installing TeX Live to the print shop. You do not need to know LaTeX.

## What you need

- **TeX Live or MacTeX 2026 or newer**, the full installation, up to date. The classes need LuaLaTeX. `dbfdoc` is tested with LaTeX 2025-11-01 and 2026-11-01. `dbftalk` builds on [`ltx-talk`](https://ctan.org/pkg/ltx-talk), a new class of the LaTeX team for accessible slides. It needs LaTeX 2026-06-01 or newer and is tested with `ltx-talk` 0.6.17 of December 2026.
- **Facit**, if you have it from the association's Adobe Fonts subscription. Put the files into a folder `fonts` beside your document or into `dbf/fonts/`; git ignores them. Never commit them and never pass them on (D-058 of the design system); the PDF files you make may be shared. Without Facit, documents are set in Inter, which comes with TeX Live. That is fine in print, too. Slides always use Inter.

## Write a document or a talk

```sh
cp -r starter my-report     # the copy has to lie beside the folder dbf
cd my-report
latexmk bericht             # makes bericht.pdf, a document
latexmk vortrag             # makes vortrag.pdf, a talk
```

The file `latexmkrc` in the folder tells LaTeX where the classes are and starts LuaLaTeX. To use them in any folder, copy `dbf/` to your personal texmf folder: `~/Library/texmf/tex/latex/` on a Mac, `~/texmf/tex/latex/` on Linux. The manual also explains this for Windows and for editors.

| Folder | Content |
| --- | --- |
| `dbf/` | the two classes `dbfdoc.cls` and `dbftalk.cls`, and what they share |
| `starter/` | a small report and a small talk with placeholders (in German) |
| `sample/` | the sample document and the sample talk, with their code |
| `manual/` | the manual in both languages |
| `scripts/` | takes over changes of the design system |

## Check a PDF

The classes stop or warn you when a picture has no alternative text, a table has no header cells, a heading leaves out a level, or a slide is too full. Whether a PDF follows PDF/UA-1 is checked by [veraPDF](https://verapdf.org/):

```sh
verapdf -f ua1 --format text bericht.pdf
```

No program can tell whether an alternative text fits its picture or whether a link says where it leads. Read those yourself, and listen to the PDF with a screen reader.

The newer standard PDF/UA-2 works, too: write `pdfversion = 2.0` and `pdfstandard = ua-2` into the first command of the document, and check with `-f ua2`. The samples pass both. PDF/UA-1 stays the default, because more programs know it.

## Make a file for the print shop

`\documentclass[print]{dbfdoc}` adds 3 mm bleed and mirrors the pages. Some print shops ask for CMYK colours or for PDF/X-4, a standard for files that go to a print shop. With `print=cmyk`, the class also calculates the ink values of every colour and writes such a file. Photos, screenshots and gradients stay RGB with a colour profile, which the standard allows. The manual says what to ask the print shop and how to use another profile or other ink values.

The ink values of the design system are provisional (its decision D-050), so order a proof before you print.

## Look after the template

- **A change of the design system:** `texlua scripts/build-assets.lua` reads the tokens, the slides, the logo, the motifs and the symbols from `../design-system` and writes the two files `dbf/*-tokens.tex` and the folder `dbf/assets/`. It also needs Node.js. Never edit those files by hand.
- **A change of a class:** build the samples, the starter files and both manuals, look at every page, and check each PDF with veraPDF. Build them on a computer with Facit, because the PDF files are part of this repository.

  ```sh
  (cd sample && latexmk musterdokument mustervortrag)
  (cd starter && latexmk bericht vortrag)
  (cd manual && latexmk handbuch manual)
  ```

- **A change of a drawing:** `latexmk` in `sample/pictures/` or `manual/pictures/` builds all drawings of that folder. Then build the samples or the manuals again. After a change of the slides, build the drawings of the manual, because one of them shows the sample talk.
- **A change of the code for the print shop** (`dbf/dbfdoc-cmyk.lua`, `dbf/dbfcommon-pictures.lua` and section 15 of `dbfdoc.cls`): build a document with `print=cmyk`, and have the PDF checked by a print shop or with the preflight of Acrobat Pro. veraPDF does not check PDF/X-4.
- **An update of TeX Live:** do the same as after a change of a class. The LaTeX team is still working on tagged PDF, and what the classes build on can change, `ltx-talk` most of all.
- **A new version:** the manual says in its chapter "Looking after the template" how to publish a release. The design system links to the files of the latest release, so keep their names.

What the classes cannot do: in documents, notices, listings and other boxes must fit on one page. They cannot hold footnotes, and neither can pictures, charts and short tables. There are no parts above chapters. Talks have no speaker notes, no animations and no captions. Some packages do not go together with the classes. The manual names them, and it explains every message.

Have you found an error? Please open an [issue](https://github.com/digitale-barrierefreiheit/tex/issues), or write to [verein@digitale-barrierefreiheit.org](mailto:verein@digitale-barrierefreiheit.org).

## Licence

The licences are those of the design system (its decisions D-057, D-063 and D-097), which explains them in German on the page [Lizenzen](https://design.digitale-barrierefreiheit.org/lizenzen). The association decided on 2026-12-24 that they apply here, too.

- **Code and the association's own symbols: [MIT](LICENSE).** The classes with their Lua functions and tokens, the scripts, the starter files and the code samples in the documents, and in `dbf/assets/icons/` the symbols that the association has drawn itself.
- **Texts and images: [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).** The samples, the manual, their drawings and this file.
- **Excluded: the brand.** The logo, the name "Digitale Barrierefreiheit e.V." and the motifs taken from the logo, with everything in `dbf/assets/logo/` and `dbf/assets/motifs/`. The association keeps all rights: ask before you use them for anything but the association's own work. If you make something that is not from the association, leave them out.
- **Nobody else speaks for the association.** The licences cover code, symbols, texts and images. None of them allows you to appear under the association's name, to speak or act in it – such as writing letters, signing contracts or asking for money, data or signatures –, or to say that the association has checked or recommends your work: ask before. Never claim that it has said something that it has not. Without asking you may name the association, report about it, quote it word for word with the source, and say that you use its template.
- **Material of others keeps its licence:** Literata (SIL Open Font License, `dbf/literata/OFL.txt`) and the symbols from Tabler Icons (MIT, `LICENSES/tabler-icons.txt`). Facit is not part of this repository.
