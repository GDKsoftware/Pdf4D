import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.io.PrintStream;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Collections;
import java.util.GregorianCalendar;
import java.util.IdentityHashMap;
import java.util.List;
import java.util.Map;
import java.util.TimeZone;
import java.util.TreeMap;
import java.awt.geom.GeneralPath;
import java.awt.geom.PathIterator;
import java.lang.reflect.Method;

import javax.crypto.Cipher;
import javax.crypto.spec.SecretKeySpec;

import java.awt.color.ICC_ColorSpace;
import java.awt.color.ICC_Profile;
import org.apache.fontbox.cff.CFFCIDFont;
import org.apache.fontbox.cff.CFFFont;
import org.apache.fontbox.cff.CFFType1Font;
import org.apache.fontbox.ttf.GlyphTable;
import org.apache.fontbox.ttf.OTFParser;
import org.apache.fontbox.ttf.OpenTypeFont;
import org.apache.fontbox.ttf.TTFParser;
import org.apache.fontbox.ttf.TrueTypeFont;
import org.apache.fontbox.type1.Type1Font;
import org.apache.pdfbox.Loader;
import org.apache.pdfbox.io.RandomAccessReadBufferedFile;
import org.apache.pdfbox.cos.COSArray;
import org.apache.pdfbox.cos.COSBase;
import org.apache.pdfbox.cos.COSBoolean;
import org.apache.pdfbox.cos.COSDictionary;
import org.apache.pdfbox.cos.COSDocument;
import org.apache.pdfbox.cos.COSFloat;
import org.apache.pdfbox.cos.COSInteger;
import org.apache.pdfbox.cos.COSName;
import org.apache.pdfbox.cos.COSNull;
import org.apache.pdfbox.cos.COSObject;
import org.apache.pdfbox.cos.COSObjectKey;
import org.apache.pdfbox.cos.COSStream;
import org.apache.pdfbox.cos.COSString;
import org.apache.pdfbox.pdmodel.PDDocument;
import org.apache.pdfbox.pdmodel.PDDocumentCatalog;
import org.apache.pdfbox.pdmodel.PDDocumentInformation;
import org.apache.pdfbox.pdmodel.PDDocumentNameDictionary;
import org.apache.pdfbox.pdmodel.PDPage;
import org.apache.pdfbox.pdmodel.PDPageContentStream;
import org.apache.pdfbox.pdmodel.common.PDMetadata;
import org.apache.pdfbox.pdmodel.common.PDNameTreeNode;
import org.apache.pdfbox.pdmodel.common.PDPageLabels;
import org.apache.pdfbox.pdmodel.common.PDRectangle;
import org.apache.pdfbox.pdmodel.common.PDStream;
import org.apache.pdfbox.pdmodel.common.function.PDFunction;
import org.apache.pdfbox.pdmodel.common.filespecification.PDComplexFileSpecification;
import org.apache.pdfbox.pdmodel.common.filespecification.PDEmbeddedFile;
import org.apache.pdfbox.pdmodel.encryption.AccessPermission;
import org.apache.pdfbox.pdmodel.encryption.InvalidPasswordException;
import org.apache.pdfbox.pdmodel.encryption.PDEncryption;
import org.apache.pdfbox.pdmodel.encryption.StandardProtectionPolicy;
import org.apache.pdfbox.pdmodel.encryption.StandardSecurityHandler;
import org.apache.pdfbox.pdmodel.font.FontInfo;
import org.apache.pdfbox.pdmodel.font.FontMapper;
import org.apache.pdfbox.pdmodel.font.FontMappers;
import org.apache.pdfbox.pdmodel.font.FontProvider;
import org.apache.pdfbox.pdmodel.font.PDFont;
import org.apache.pdfbox.pdmodel.font.PDType1Font;
import org.apache.pdfbox.pdmodel.font.PDVectorFont;
import org.apache.pdfbox.pdmodel.PDResources;
import org.apache.pdfbox.pdmodel.font.Standard14Fonts;
import org.apache.pdfbox.pdmodel.interactive.documentnavigation.outline.PDDocumentOutline;
import org.apache.pdfbox.pdmodel.interactive.documentnavigation.outline.PDOutlineItem;
import org.apache.pdfbox.pdmodel.interactive.documentnavigation.outline.PDOutlineNode;
import org.apache.pdfbox.pdmodel.interactive.form.PDAcroForm;
import org.apache.pdfbox.pdmodel.interactive.form.PDCheckBox;
import org.apache.pdfbox.pdmodel.interactive.form.PDChoice;
import org.apache.pdfbox.pdmodel.interactive.form.PDComboBox;
import org.apache.pdfbox.pdmodel.interactive.form.PDField;
import org.apache.pdfbox.pdmodel.interactive.form.PDListBox;
import org.apache.pdfbox.pdmodel.interactive.form.PDNonTerminalField;
import org.apache.pdfbox.pdmodel.interactive.form.PDPushButton;
import org.apache.pdfbox.pdmodel.interactive.form.PDRadioButton;
import org.apache.pdfbox.pdmodel.interactive.form.PDSignatureField;
import org.apache.pdfbox.pdmodel.interactive.form.PDTextField;
import org.apache.pdfbox.pdmodel.interactive.annotation.PDAnnotationWidget;
import org.apache.pdfbox.pdmodel.interactive.digitalsignature.PDSignature;
import org.apache.pdfbox.pdmodel.interactive.digitalsignature.SignatureOptions;
import org.apache.pdfbox.pdfwriter.compress.CompressParameters;
import org.apache.pdfbox.util.DateConverter;
import org.apache.pdfbox.contentstream.PDFStreamEngine;
import org.apache.pdfbox.contentstream.operator.DrawObject;
import org.apache.pdfbox.contentstream.operator.Operator;
import org.apache.pdfbox.contentstream.operator.OperatorName;
import org.apache.pdfbox.contentstream.operator.state.Concatenate;
import org.apache.pdfbox.contentstream.operator.state.Restore;
import org.apache.pdfbox.contentstream.operator.state.Save;
import org.apache.pdfbox.contentstream.operator.state.SetGraphicsStateParameters;
import org.apache.pdfbox.contentstream.operator.state.SetMatrix;
import org.apache.pdfbox.pdmodel.graphics.PDXObject;
import org.apache.pdfbox.pdmodel.graphics.form.PDFormXObject;
import org.apache.pdfbox.pdmodel.graphics.image.PDImageXObject;
import org.apache.pdfbox.pdmodel.graphics.image.PDInlineImage;
import org.apache.pdfbox.util.Matrix;
import org.apache.pdfbox.text.PDFTextStripper;
import org.apache.pdfbox.text.TextPosition;

/**
 * Pdf4D golden oracle. Writes the canonical dump format described in docs/golden-format.md.
 *
 * Usage:
 *   java -cp lib/pdfbox-app-3.0.8.jar Pdf4DOracle.java dump    file.pdf [password]
 *   java -cp lib/pdfbox-app-3.0.8.jar Pdf4DOracle.java --prepare out.pdf
 *   java -cp lib/pdfbox-app-3.0.8.jar Pdf4DOracle.java --encrypt in.pdf out.pdf user owner alg [--nometa]
 *   java -cp lib/pdfbox-app-3.0.8.jar Pdf4DOracle.java --make-signed outdir
 *   java -cp lib/pdfbox-app-3.0.8.jar Pdf4DOracle.java signatures file.pdf [password]
 *   java -cp lib/pdfbox-app-3.0.8.jar Pdf4DOracle.java text    file.pdf [password]
 *   java -cp lib/pdfbox-app-3.0.8.jar Pdf4DOracle.java positions file.pdf [password]
 *   java -cp lib/pdfbox-app-3.0.8.jar Pdf4DOracle.java image-locations file.pdf [password]
 *   java -cp lib/pdfbox-app-3.0.8.jar Pdf4DOracle.java make-render-tests ccitt outdir tifdir
 *   java -cp lib/pdfbox-app-3.0.8.jar Pdf4DOracle.java render file.pdf dpi outdir [password] [only-page]
 *   java -cp lib/pdfbox-app-3.0.8.jar Pdf4DOracle.java --font-widths font.(ttf|otf|pfb)
 *   java -cp lib/pdfbox-app-3.0.8.jar Pdf4DOracle.java --glyph-paths font.(otf|pfb|ttf)
 *   java -cp lib/pdfbox-app-3.0.8.jar Pdf4DOracle.java --pdf-glyph-paths file.pdf FontName first-last
 *   java -cp lib/pdfbox-app-3.0.8.jar Pdf4DOracle.java --function spec.txt
 *   java -cp lib/pdfbox-app-3.0.8.jar Pdf4DOracle.java --color (profile.icc|DeviceCMYK) c1 c2 ...
 *   java -cp lib/pdfbox-app-3.0.8.jar Pdf4DOracle.java --color-batch spec.txt
 *   java -cp lib/pdfbox-app-3.0.8.jar Pdf4DOracle.java --color-pdf-batch spec.txt
 *   (a bare "file.pdf [password]" is the same as "dump")
 *
 * Every mode runs with a hermetic font mapper: no system fonts, only embedded fonts, the standard 14
 * and the LiberationSans fallback of PDFBox.
 */
public class Pdf4DOracle
{
    private static final List<String> IMAGE_FILTERS = List.of("DCTDecode", "DCT", "JPXDecode",
            "JBIG2Decode", "CCITTFaxDecode", "CCF");

    public static void main(String[] args) throws Exception
    {
        PrintStream out = new PrintStream(System.out, false, "UTF-8");
        try
        {
            makeFontsHermetic();
        }
        catch (Throwable t)
        {
            // Never a golden: without the hermetic setup every result would depend on the installed fonts
            System.err.println("Cannot set up the hermetic font mapper");
            t.printStackTrace();
            System.exit(1);
        }
        try
        {
            if (args.length >= 2 && args[0].equals("--font-widths"))
            {
                out.print(fontWidths(new File(args[1])));
            }
            else if (args.length >= 2 && args[0].equals("--glyph-paths"))
            {
                out.print(glyphPaths(new File(args[1])));
            }
            else if (args.length >= 2 && args[0].equals("--function"))
            {
                out.print(functionCases(new File(args[1])));
            }
            else if (args.length >= 3 && args[0].equals("--color"))
            {
                StringBuilder sb = new StringBuilder();
                ICC_ColorSpace space = loadColorSpace(args[1], -1);
                float[] input = new float[args.length - 2];
                for (int i = 0; i < input.length; i++)
                {
                    input[i] = Float.parseFloat(args[i + 2]);
                }
                for (float f : space.toRGB(input))
                {
                    sb.append(f).append(' ');
                }
                out.println(sb.toString().trim());
            }
            else if (args.length >= 2 && args[0].equals("--color-batch"))
            {
                out.print(colorCases(new File(args[1])));
            }
            else if (args.length >= 2 && args[0].equals("--color-pdf-batch"))
            {
                out.print(colorPdfCases(new File(args[1])));
            }
            else if (args.length >= 4 && args[0].equals("--pdf-glyph-paths"))
            {
                out.print(pdfGlyphPaths(new File(args[1]), args[2], args[3]));
            }
            else if (args.length >= 2 && args[0].equals("text"))
            {
                out.print(text(new File(args[1]), args.length > 2 ? args[2] : ""));
            }
            else if (args.length >= 3 && args[0].equals("images"))
            {
                out.print(images(new File(args[1]), new File(args[2]), args.length > 3 ? args[3] : ""));
            }
            else if (args.length >= 3 && args[0].equals("make-render-tests"))
            {
                makeRenderTests(args[1], new File(args[2]), args.length > 3 ? new File(args[3]) : null);
            }
            else if (args.length >= 4 && args[0].equals("render"))
            {
                out.print(render(new File(args[1]), Float.parseFloat(args[2]), new File(args[3]),
                        args.length > 4 ? pw(args[4]) : "", args.length > 5 ? Integer.parseInt(args[5]) : 0));
            }
            else if (args.length >= 2 && args[0].equals("positions"))
            {
                out.print(positions(new File(args[1]), args.length > 2 ? args[2] : ""));
            }
            else if (args.length >= 2 && args[0].equals("image-locations"))
            {
                out.print(imageLocations(new File(args[1]), args.length > 2 ? args[2] : ""));
            }
            else if (args.length >= 2 && args[0].equals("--prepare"))
            {
                prepareBase(new File(args[1]));
            }
            else if (args.length >= 2 && args[0].equals("--make-signed"))
            {
                makeSigned(new File(args[1]));
            }
            else if (args.length >= 2 && args[0].equals("signatures"))
            {
                out.print(signatures(new File(args[1]), args.length > 2 ? args[2] : ""));
            }
            else if (args.length >= 6 && args[0].equals("--encrypt"))
            {
                encrypt(new File(args[1]), new File(args[2]), pw(args[3]), pw(args[4]), args[5],
                        args.length > 6 && args[6].equals("--nometa"));
            }
            else
            {
                int i = args.length > 0 && args[0].equals("dump") ? 1 : 0;
                String password = args.length > i + 1 ? args[i + 1] : "";
                out.print(dump(new File(args[i]), password));
            }
        }
        catch (Throwable t)
        {
            if (args.length > 0 && (args[0].startsWith("--")))
            {
                t.printStackTrace();
                System.exit(1);
            }
            out.print("load-error: parse\n");
        }
        out.flush();
        System.exit(0);
    }

    /** "<empty>" stands for the empty password (an empty command line argument gets lost on Windows). */
    static String pw(String s)
    {
        return s.equals("<empty>") ? "" : s;
    }

    // ------------------------------------------------------------------ make-render-tests

    /**
     * Writes the render test files that need the PDFBox API: ccitt.pdf, with the CCITT images of the TIFF files in
     * tifDir (ccittg3.tif is Group 3, ccittg4.tif is Group 4) made by CCITTFactory, the same with /BlackIs1 and an image
     * mask. The other test files come from tools/oracle/make-render-pdfs.py.
     */
    static void makeRenderTests(String name, File outDir, File tifDir) throws Exception
    {
        if (!name.equals("ccitt"))
        {
            throw new IllegalArgumentException("unknown render test file " + name);
        }
        outDir.mkdirs();
        try (PDDocument doc = new PDDocument())
        {
            PDPage page = new PDPage(new PDRectangle(400, 300));
            doc.addPage(page);
            org.apache.pdfbox.pdmodel.graphics.image.PDImageXObject g4 =
                    org.apache.pdfbox.pdmodel.graphics.image.CCITTFactory.createFromFile(doc, new File(tifDir, "ccittg4.tif"));
            org.apache.pdfbox.pdmodel.graphics.image.PDImageXObject g3 =
                    org.apache.pdfbox.pdmodel.graphics.image.CCITTFactory.createFromFile(doc, new File(tifDir, "ccittg3.tif"));
            org.apache.pdfbox.pdmodel.graphics.image.PDImageXObject g4Black =
                    org.apache.pdfbox.pdmodel.graphics.image.CCITTFactory.createFromFile(doc, new File(tifDir, "ccittg4.tif"));
            COSDictionary parms = (COSDictionary) g4Black.getCOSObject().getDictionaryObject(COSName.DECODE_PARMS);
            parms.setBoolean(COSName.getPDFName("BlackIs1"), true);
            org.apache.pdfbox.pdmodel.graphics.image.PDImageXObject mask =
                    org.apache.pdfbox.pdmodel.graphics.image.CCITTFactory.createFromFile(doc, new File(tifDir, "ccittg4.tif"));
            mask.getCOSObject().setBoolean(COSName.IMAGE_MASK, true);
            mask.getCOSObject().removeItem(COSName.COLORSPACE);
            try (PDPageContentStream content = new PDPageContentStream(doc, page))
            {
                content.setNonStrokingColor(0.9f, 0.9f, 0.6f);
                content.addRect(0, 0, 400, 300);
                content.fill();
                content.drawImage(g4, 10, 160, 192, 128);
                content.drawImage(g3, 210, 160, 192, 128);
                content.drawImage(g4Black, 10, 20, 96, 64);
                content.setNonStrokingColor(0.8f, 0.1f, 0.1f);
                content.drawImage(mask, 120, 20, 96, 64);
                content.drawImage(g4, 230, 20, 48, 32);
            }
            doc.setVersion(1.7f);
            doc.save(new File(outDir, name + ".pdf"));
        }
    }

    // ------------------------------------------------------------------ render

    private static final int MAX_RENDER_PAGES = 50;

    /**
     * Renders the pages 1 to min(pages, 50) with PDFRenderer.renderImageWithDPI(page, dpi, ImageType.RGB) to
     * outDir/&lt;name&gt;.p&lt;nnn&gt;.png (name: -Dpdf4d.render.name, default the file name) and lists them: "page n w h ok" or "page n error Class" per page,
     * or "load-error: kind". onlyPage (not 0) renders that page only.
     */
    static String render(File file, float dpi, File outDir, String password, int onlyPage) throws Exception
    {
        System.setProperty("java.awt.headless", "true");
        PDDocument doc;
        try
        {
            doc = Loader.loadPDF(file, password);
        }
        catch (InvalidPasswordException e)
        {
            return "load-error: wrong-password\n";
        }
        catch (Throwable t)
        {
            return "load-error: " + classifyLoadError(t) + "\n";
        }
        StringBuilder sb = new StringBuilder();
        outDir.mkdirs();
        // The name of the golden files (path with __, with .pdf) comes from the script; without it the file name is used
        String name = System.getProperty("pdf4d.render.name", file.getName());
        try (doc)
        {
            int pageCount = 0;
            try
            {
                for (PDPage p : doc.getPages())
                {
                    pageCount++;
                }
            }
            catch (Throwable t)
            {
                // the pages found so far count
            }
            if (pageCount == 0)
            {
                // an empty listing would be taken for a failed run
                sb.append("pages: 0\n");
            }
            int last = Math.min(pageCount, MAX_RENDER_PAGES);
            org.apache.pdfbox.rendering.PDFRenderer renderer = new org.apache.pdfbox.rendering.PDFRenderer(doc);
            for (int n = 1; n <= last; n++)
            {
                if (onlyPage != 0 && n != onlyPage)
                {
                    continue;
                }
                try
                {
                    java.awt.image.BufferedImage image = renderer.renderImageWithDPI(n - 1, dpi,
                            org.apache.pdfbox.rendering.ImageType.RGB);
                    writePng(image, new File(outDir, String.format("%s.p%03d.png", name, n)));
                    sb.append("page ").append(n).append(' ').append(image.getWidth()).append(' ')
                            .append(image.getHeight()).append(" ok\n");
                }
                catch (Throwable t)
                {
                    sb.append("page ").append(n).append(" error ").append(t.getClass().getSimpleName()).append('\n');
                }
            }
        }
        catch (Throwable t)
        {
            // a failing close
        }
        return sb.toString();
    }

    /** PNG with the strongest compression of the Java writer, to keep the reference files small. */
    static void writePng(java.awt.image.BufferedImage image, File target) throws IOException
    {
        javax.imageio.ImageWriter writer = javax.imageio.ImageIO.getImageWritersByFormatName("png").next();
        javax.imageio.ImageWriteParam param = writer.getDefaultWriteParam();
        param.setCompressionMode(javax.imageio.ImageWriteParam.MODE_EXPLICIT);
        param.setCompressionQuality(0.0f);
        try (javax.imageio.stream.ImageOutputStream stream = javax.imageio.ImageIO.createImageOutputStream(target))
        {
            writer.setOutput(stream);
            writer.write(null, new javax.imageio.IIOImage(image, null, null), param);
        }
        finally
        {
            writer.dispose();
        }
    }

    // ------------------------------------------------------------------ dump

    static String dump(File file, String password)
    {
        StringBuilder sb = new StringBuilder();
        PDDocument doc;
        try
        {
            doc = Loader.loadPDF(file, password);
        }
        catch (InvalidPasswordException e)
        {
            return "load-error: wrong-password\n";
        }
        catch (Throwable t)
        {
            return "load-error: " + classifyLoadError(t) + "\n";
        }
        try (doc)
        {
            dumpDocument(doc, sb);
        }
        catch (Throwable t)
        {
            // dumpDocument guards every section itself; this only catches a failing close
        }
        return sb.toString();
    }

    static String classifyLoadError(Throwable t)
    {
        for (Throwable c = t; c != null; c = c.getCause())
        {
            if (c instanceof InvalidPasswordException)
            {
                return "wrong-password";
            }
            String m = c.getMessage() == null ? "" : c.getMessage().toLowerCase();
            if (m.contains("security handler") || m.contains("unsupported") || m.contains("not supported")
                    || m.contains("unknown encryption") || m.contains("unknown algorithm")
                    || m.contains("public key") || m.contains("decryption material"))
            {
                return "unsupported";
            }
        }
        return "parse";
    }

    static void dumpDocument(PDDocument doc, StringBuilder sb)
    {
        // version
        try
        {
            sb.append("version: ").append(Float.toString(doc.getVersion())).append('\n');
        }
        catch (Throwable t)
        {
            sb.append("version: error\n");
        }
        // encrypted, permissions
        boolean encrypted = doc.isEncrypted();
        sb.append("encrypted: ").append(encrypted).append('\n');
        String perms = "none";
        if (encrypted)
        {
            try
            {
                perms = Integer.toString(doc.getEncryption().getPermissions());
            }
            catch (Throwable t)
            {
                perms = "error";
            }
        }
        sb.append("permissions: ").append(perms).append('\n');

        PDDocumentCatalog catalog = null;
        try
        {
            catalog = doc.getDocumentCatalog();
        }
        catch (Throwable t)
        {
            // handled below
        }

        // pages
        List<PDPage> pages = new ArrayList<>();
        boolean pagesFailed = false;
        try
        {
            for (PDPage p : doc.getPages())
            {
                pages.add(p);
            }
        }
        catch (Throwable t)
        {
            pagesFailed = true;
        }
        sb.append("pages: ").append(pagesFailed && pages.isEmpty() ? "error" : Integer.toString(pages.size()))
                .append('\n');
        String[] labels = null;
        try
        {
            PDPageLabels pageLabels = catalog == null ? null : catalog.getPageLabels();
            if (pageLabels != null)
            {
                labels = pageLabels.getLabelsByPageIndices();
            }
        }
        catch (Throwable t)
        {
            labels = null;
        }
        for (int i = 0; i < pages.size(); i++)
        {
            PDPage p = pages.get(i);
            try
            {
                String label = labels != null && i < labels.length && labels[i] != null ? labels[i] : "";
                sb.append("page ").append(i + 1).append(": media=").append(rect(p.getMediaBox()))
                        .append(" crop=").append(rect(p.getCropBox()))
                        .append(" rotate=").append(p.getRotation())
                        .append(" label=").append(escapeText(label)).append('\n');
            }
            catch (Throwable t)
            {
                sb.append("page ").append(i + 1).append(": error\n");
            }
        }

        // info
        dumpInfo(doc, sb);

        // xmp
        String xmp = "none";
        try
        {
            if (catalog != null)
            {
                PDMetadata md = catalog.getMetadata();
                if (md != null)
                {
                    xmp = Integer.toString(md.exportXMPMetadata().available());
                }
            }
        }
        catch (Throwable t)
        {
            xmp = "error";
        }
        sb.append("xmp: ").append(xmp).append('\n');

        // outline
        try
        {
            PDDocumentOutline outline = catalog == null ? null : catalog.getDocumentOutline();
            if (outline != null)
            {
                dumpOutline(doc, pages, outline, 0, sb, new IdentityHashMap<>());
            }
        }
        catch (Throwable t)
        {
            sb.append("outline: error\n");
        }

        // fields
        try
        {
            PDAcroForm form = catalog == null ? null : catalog.getAcroForm(null);
            if (form != null)
            {
                for (PDField f : form.getFieldTree())
                {
                    dumpField(f, sb);
                }
            }
        }
        catch (Throwable t)
        {
            sb.append("field: error\n");
        }

        // attachments
        try
        {
            PDDocumentNameDictionary names = catalog == null ? null : catalog.getNames();
            if (names != null && names.getEmbeddedFiles() != null)
            {
                dumpAttachments(names.getEmbeddedFiles(), sb, 0);
            }
        }
        catch (Throwable t)
        {
            sb.append("attachment: error\n");
        }

        // objects
        dumpObjects(doc, sb);
    }

    static void dumpInfo(PDDocument doc, StringBuilder sb)
    {
        try
        {
            COSBase infoBase = doc.getDocument().getTrailer().getDictionaryObject(COSName.INFO);
            if (!(infoBase instanceof COSDictionary))
            {
                return;
            }
            COSDictionary info = (COSDictionary) infoBase;
            TreeMap<String, String> lines = new TreeMap<>();
            for (Map.Entry<COSName, COSBase> e : info.entrySet())
            {
                String key = nameText(e.getKey().getName());
                String value;
                try
                {
                    COSBase v = info.getDictionaryObject(e.getKey());
                    if (v instanceof COSString)
                    {
                        String iso = null;
                        if (e.getKey().equals(COSName.CREATION_DATE) || e.getKey().equals(COSName.MOD_DATE))
                        {
                            Calendar c = info.getDate(e.getKey());
                            if (c != null)
                            {
                                iso = isoDate(c);
                            }
                        }
                        value = iso != null ? iso : escapeText(((COSString) v).getString());
                    }
                    else
                    {
                        value = canonical(v);
                    }
                }
                catch (Throwable t)
                {
                    value = "<error>";
                }
                lines.put(key, value);
            }
            for (Map.Entry<String, String> e : lines.entrySet())
            {
                sb.append("info ").append(e.getKey()).append(": ").append(e.getValue()).append('\n');
            }
        }
        catch (Throwable t)
        {
            sb.append("info: error\n");
        }
    }

    static String isoDate(Calendar c)
    {
        int offset = c.get(Calendar.ZONE_OFFSET) + c.get(Calendar.DST_OFFSET);
        int minutes = Math.abs(offset) / 60000;
        return String.format("%04d-%02d-%02dT%02d:%02d:%02d%s%02d:%02d", c.get(Calendar.YEAR),
                c.get(Calendar.MONTH) + 1, c.get(Calendar.DAY_OF_MONTH), c.get(Calendar.HOUR_OF_DAY),
                c.get(Calendar.MINUTE), c.get(Calendar.SECOND), offset < 0 ? "-" : "+", minutes / 60,
                minutes % 60);
    }

    static void dumpOutline(PDDocument doc, List<PDPage> pages, PDOutlineNode node, int level,
            StringBuilder sb, IdentityHashMap<COSDictionary, Boolean> seen) throws IOException
    {
        for (PDOutlineItem item : node.children())
        {
            if (seen.put(item.getCOSObject(), Boolean.TRUE) != null || level > 64)
            {
                continue;
            }
            String title = item.getTitle();
            String target = "?";
            try
            {
                PDPage page = item.findDestinationPage(doc);
                if (page != null)
                {
                    int idx = -1;
                    for (int i = 0; i < pages.size(); i++)
                    {
                        if (pages.get(i).getCOSObject() == page.getCOSObject())
                        {
                            idx = i;
                            break;
                        }
                    }
                    if (idx >= 0)
                    {
                        target = Integer.toString(idx + 1);
                    }
                }
            }
            catch (Throwable t)
            {
                target = "?";
            }
            sb.append("outline: ");
            for (int i = 0; i < level; i++)
            {
                sb.append("  ");
            }
            sb.append(escapeText(title == null ? "" : title)).append(" -> ").append(target).append('\n');
            dumpOutline(doc, pages, item, level + 1, sb, seen);
        }
    }

    static void dumpField(PDField f, StringBuilder sb)
    {
        String name;
        String kind;
        String value = "";
        try
        {
            name = escapeText(f.getFullyQualifiedName());
        }
        catch (Throwable t)
        {
            name = "<error>";
        }
        if (f instanceof PDNonTerminalField)
        {
            kind = "nonterminal";
        }
        else if (f instanceof PDCheckBox)
        {
            kind = "checkbox";
        }
        else if (f instanceof PDRadioButton)
        {
            kind = "radio";
        }
        else if (f instanceof PDPushButton)
        {
            kind = "pushbutton";
        }
        else if (f instanceof PDComboBox)
        {
            kind = "combo";
        }
        else if (f instanceof PDListBox)
        {
            kind = "list";
        }
        else if (f instanceof PDTextField)
        {
            kind = "text";
        }
        else if (f instanceof PDSignatureField)
        {
            kind = "signature";
        }
        else
        {
            kind = "unknown";
        }
        try
        {
            if (f instanceof PDNonTerminalField)
            {
                value = "";
            }
            else if (f instanceof PDChoice)
            {
                List<String> vals = ((PDChoice) f).getValue();
                StringBuilder v = new StringBuilder();
                for (int i = 0; i < vals.size(); i++)
                {
                    if (i > 0)
                    {
                        v.append(',');
                    }
                    v.append(escapeText(vals.get(i)));
                }
                value = v.toString();
            }
            else
            {
                String s = f.getValueAsString();
                value = escapeText(s == null ? "" : s);
            }
        }
        catch (Throwable t)
        {
            value = "<error>";
        }
        sb.append("field: ").append(name).append(" | ").append(kind).append(" | ").append(value).append('\n');
    }

    static void dumpAttachments(PDNameTreeNode<PDComplexFileSpecification> node, StringBuilder sb, int depth)
            throws IOException
    {
        if (depth > 64)
        {
            return;
        }
        List<PDNameTreeNode<PDComplexFileSpecification>> kids = node.getKids();
        if (kids != null)
        {
            for (PDNameTreeNode<PDComplexFileSpecification> kid : kids)
            {
                dumpAttachments(kid, sb, depth + 1);
            }
            return;
        }
        Map<String, PDComplexFileSpecification> names = node.getNames();
        if (names == null)
        {
            return;
        }
        for (Map.Entry<String, PDComplexFileSpecification> e : names.entrySet())
        {
            String fileName = e.getKey();
            String size = "?";
            try
            {
                PDComplexFileSpecification spec = e.getValue();
                String fn = spec.getFilename();
                if (fn != null)
                {
                    fileName = fn;
                }
                PDEmbeddedFile ef = spec.getEmbeddedFile();
                if (ef != null && ef.getSize() >= 0)
                {
                    size = Integer.toString(ef.getSize());
                }
            }
            catch (Throwable t)
            {
                // keep defaults
            }
            sb.append("attachment: ").append(escapeText(fileName)).append(" | ").append(size).append('\n');
        }
    }

    static void dumpObjects(PDDocument doc, StringBuilder sb)
    {
        COSDocument cos = doc.getDocument();
        List<COSObjectKey> keys = new ArrayList<>(cos.getXrefTable().keySet());
        Collections.sort(keys, (a, b) -> a.getNumber() != b.getNumber()
                ? Long.compare(a.getNumber(), b.getNumber())
                : Integer.compare(a.getGeneration(), b.getGeneration()));
        for (COSObjectKey key : keys)
        {
            String prefix = "object " + key.getNumber() + " " + key.getGeneration() + ": ";
            try
            {
                COSBase base = cos.getObjectFromPool(key).getObject();
                if (base == null)
                {
                    sb.append(prefix).append("error\n");
                    continue;
                }
                if (base instanceof COSDictionary)
                {
                    COSBase type = ((COSDictionary) base).getDictionaryObject(COSName.TYPE);
                    if (COSName.OBJ_STM.equals(type) || COSName.XREF.equals(type))
                    {
                        continue; // structural stream carriers are not part of the dump
                    }
                }
                sb.append(prefix).append(canonicalTop(base)).append('\n');
            }
            catch (Throwable t)
            {
                sb.append(prefix).append("error\n");
            }
        }
    }

    // ------------------------------------------------------- canonical form

    static String canonicalTop(COSBase base) throws IOException
    {
        if (base instanceof COSStream)
        {
            return canonicalStream((COSStream) base);
        }
        return canonical(base);
    }

    static String canonicalStream(COSStream stream) throws IOException
    {
        String dict = canonicalDictionary(stream);
        try
        {
            PDStream pd = new PDStream(stream);
            List<COSName> filters = pd.getFilters();
            int stop = -1;
            for (int i = 0; i < filters.size(); i++)
            {
                if (IMAGE_FILTERS.contains(filters.get(i).getName()))
                {
                    stop = i;
                    break;
                }
            }
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            try (InputStream is = pd.createInputStream(IMAGE_FILTERS))
            {
                byte[] buf = new byte[65536];
                int n;
                while ((n = is.read(buf)) > 0)
                {
                    md.update(buf, 0, n);
                }
            }
            StringBuilder r = new StringBuilder(dict).append(" stream");
            if (stop >= 0)
            {
                r.append(" partial=");
                for (int i = stop; i < filters.size(); i++)
                {
                    if (i > stop)
                    {
                        r.append(',');
                    }
                    r.append(filters.get(i).getName());
                }
            }
            return r.append(" sha256=").append(hex(md.digest())).toString();
        }
        catch (Throwable t)
        {
            return dict + " stream error";
        }
    }

    static String canonicalDictionary(COSDictionary d) throws IOException
    {
        TreeMap<String, String> sorted = new TreeMap<>();
        for (Map.Entry<COSName, COSBase> e : d.entrySet())
        {
            sorted.put(nameText(e.getKey().getName()), canonical(e.getValue()));
        }
        StringBuilder sb = new StringBuilder("<<");
        boolean first = true;
        for (Map.Entry<String, String> e : sorted.entrySet())
        {
            if (!first)
            {
                sb.append(' ');
            }
            first = false;
            sb.append('/').append(e.getKey()).append(' ').append(e.getValue());
        }
        return sb.append(">>").toString();
    }

    static String canonical(COSBase b) throws IOException
    {
        if (b == null || b instanceof COSNull)
        {
            return "null";
        }
        if (b instanceof COSObject)
        {
            COSObjectKey k = ((COSObject) b).getKey();
            return k.getNumber() + " " + k.getGeneration() + " R";
        }
        if (b instanceof COSBoolean)
        {
            return ((COSBoolean) b).getValue() ? "true" : "false";
        }
        if (b instanceof COSInteger)
        {
            return Long.toString(((COSInteger) b).longValue());
        }
        if (b instanceof COSFloat)
        {
            return num(((COSFloat) b).floatValue());
        }
        if (b instanceof COSName)
        {
            return "/" + nameText(((COSName) b).getName());
        }
        if (b instanceof COSString)
        {
            return "<" + hex(((COSString) b).getBytes()) + ">";
        }
        if (b instanceof COSArray)
        {
            StringBuilder sb = new StringBuilder("[");
            boolean first = true;
            for (COSBase item : (COSArray) b)
            {
                if (!first)
                {
                    sb.append(' ');
                }
                first = false;
                sb.append(canonical(item));
            }
            return sb.append(']').toString();
        }
        if (b instanceof COSDictionary)
        {
            return canonicalDictionary((COSDictionary) b);
        }
        throw new IOException("unsupported COS type " + b.getClass());
    }

    // ------------------------------------------------------- hermetic fonts

    /**
     * Gives the font mapper a provider without fonts, so that the machine's installed fonts never play
     * a role: only embedded fonts, the standard 14 and the built-in LiberationSans fallback remain.
     */
    static void makeFontsHermetic() throws Exception
    {
        FontMapper mapper = FontMappers.instance();
        FontProvider empty = new FontProvider()
        {
            @Override
            public String toDebugString()
            {
                return "empty";
            }

            @Override
            public List<? extends FontInfo> getFontInfo()
            {
                return new ArrayList<FontInfo>();
            }
        };
        // FontMapperImpl is package private, so the method is reached by reflection
        Method setProvider = mapper.getClass().getMethod("setProvider", FontProvider.class);
        setProvider.setAccessible(true);
        setProvider.invoke(mapper, empty);
    }

    // ------------------------------------------------------------------ text

    static String text(File file, String password)
    {
        PDDocument doc;
        try
        {
            doc = Loader.loadPDF(file, password);
        }
        catch (InvalidPasswordException e)
        {
            return "load-error: wrong-password\n";
        }
        catch (Throwable t)
        {
            return "load-error: " + classifyLoadError(t) + "\n";
        }
        StringBuilder sb = new StringBuilder();
        try (doc)
        {
            int pageCount = 0;
            try
            {
                for (PDPage p : doc.getPages())
                {
                    pageCount++;
                }
            }
            catch (Throwable t)
            {
                // the pages found so far count, like in the dump
            }
            int last = Math.min(pageCount, 50);
            for (int n = 1; n <= last; n++)
            {
                textSection(doc, sb, "text: default page " + n, n, n, false, false);
            }
            for (int n = 1; n <= last; n++)
            {
                textSection(doc, sb, "text: sorted page " + n, n, n, true, false);
            }
            textSection(doc, sb, "text: range 2-3", 2, 3, false, false);
            textSection(doc, sb, "text: separators 1-2", 1, 2, false, true);
        }
        catch (Throwable t)
        {
            // only a failing close ends here
        }
        return sb.toString();
    }

    static void textSection(PDDocument doc, StringBuilder sb, String heading, int start, int end,
            boolean sorted, boolean separators)
    {
        sb.append(heading).append('\n');
        String text;
        try
        {
            PDFTextStripper stripper = new PDFTextStripper();
            stripper.setSortByPosition(sorted);
            stripper.setStartPage(start);
            stripper.setEndPage(end);
            if (separators)
            {
                stripper.setLineSeparator("<EOL>\n");
                stripper.setWordSeparator("<W>");
                stripper.setParagraphStart("<P>");
                stripper.setParagraphEnd("</P>");
                stripper.setPageStart("<PAGE>");
                stripper.setPageEnd("</PAGE>\n");
                stripper.setArticleStart("<A>");
                stripper.setArticleEnd("</A>");
            }
            else
            {
                stripper.setLineSeparator("\n");
                stripper.setPageEnd("\n");
            }
            text = stripper.getText(doc);
        }
        catch (Throwable t)
        {
            sb.append("error\n");
            return;
        }
        String[] lines = text.split("\n", -1);
        int count = lines.length;
        if (count > 0 && lines[count - 1].isEmpty())
        {
            count--;
        }
        for (int i = 0; i < count; i++)
        {
            String line = lines[i];
            if (line.isEmpty())
            {
                sb.append("|\n");
                continue;
            }
            String escaped = escapeText(line);
            if (line.endsWith(" "))
            {
                escaped = escaped.substring(0, escaped.length() - 1) + "\\x20";
            }
            sb.append("| ").append(escaped).append('\n');
        }
    }

    // ------------------------------------------------------------- positions

    /** Collects per line of the stripper the first and last glyph position (docs/golden-format.md, "Position goldens"). */
    static class PositionStripper extends PDFTextStripper
    {
        final StringBuilder sb = new StringBuilder();
        private TextPosition first;
        private TextPosition last;
        private int glyphs;

        PositionStripper() throws IOException
        {
            super();
        }

        @Override
        protected void startPage(PDPage page) throws IOException
        {
            sb.append("page ").append(getCurrentPageNo()).append('\n');
            super.startPage(page);
        }

        @Override
        protected void endPage(PDPage page) throws IOException
        {
            flushLine();
            super.endPage(page);
        }

        @Override
        protected void writeLineSeparator() throws IOException
        {
            flushLine();
            super.writeLineSeparator();
        }

        @Override
        protected void writeString(String text, List<TextPosition> textPositions) throws IOException
        {
            if (!textPositions.isEmpty())
            {
                if (first == null)
                {
                    first = textPositions.get(0);
                }
                last = textPositions.get(textPositions.size() - 1);
                glyphs += textPositions.size();
            }
            super.writeString(text, textPositions);
        }

        private void flushLine()
        {
            if (glyphs > 0)
            {
                sb.append("line: ").append(fixed2(first.getTextMatrix().getTranslateX())).append(' ')
                        .append(fixed2(first.getTextMatrix().getTranslateY())).append(' ')
                        .append(fixed2(last.getEndX())).append(' ').append(fixed2(last.getEndY())).append(' ')
                        .append(glyphs).append('\n');
            }
            first = null;
            last = null;
            glyphs = 0;
        }
    }

    // ------------------------------------------------------- image locations

    /**
     * PDFBox PrintImageLocations (the example of the distribution) with the inline image added: one line per image that the
     * content of a page draws, forms included, annotations not, in the order of drawing, hidden optional content included
     * (docs/golden-format.md, "Image location goldens").
     */
    static class ImageLocations extends PDFStreamEngine
    {
        final StringBuilder sb = new StringBuilder();
        private int pageNumber;
        private int imageIndex;

        ImageLocations() throws IOException
        {
            addOperator(new Concatenate(this));
            addOperator(new DrawObject(this));
            addOperator(new SetGraphicsStateParameters(this));
            addOperator(new Save(this));
            addOperator(new Restore(this));
            addOperator(new SetMatrix(this));
        }

        void process(int number, PDPage page) throws IOException
        {
            pageNumber = number;
            imageIndex = 0;
            processPage(page);
        }

        @Override
        protected void processOperator(Operator operator, List<COSBase> operands) throws IOException
        {
            String name = operator.getName();
            if (OperatorName.DRAW_OBJECT.equals(name))
            {
                COSName objectName = (COSName) operands.get(0);
                PDXObject xobject = getResources().getXObject(objectName);
                if (xobject instanceof PDImageXObject)
                {
                    PDImageXObject image = (PDImageXObject) xobject;
                    line(image.getWidth(), image.getHeight());
                }
                else if (xobject instanceof PDFormXObject)
                {
                    showForm((PDFormXObject) xobject);
                }
            }
            else if (OperatorName.BEGIN_INLINE_IMAGE.equals(name))
            {
                PDInlineImage image = new PDInlineImage(operator.getImageParameters(), operator.getImageData(), getResources());
                line(image.getWidth(), image.getHeight());
            }
            else
            {
                super.processOperator(operator, operands);
            }
        }

        private void line(int width, int height)
        {
            Matrix ctm = getGraphicsState().getCurrentTransformationMatrix();
            sb.append(pageNumber).append(' ').append(imageIndex++).append(' ').append(width).append(' ').append(height);
            sb.append(' ').append(fixed2(ctm.getValue(0, 0))).append(' ').append(fixed2(ctm.getValue(0, 1)));
            sb.append(' ').append(fixed2(ctm.getValue(1, 0))).append(' ').append(fixed2(ctm.getValue(1, 1)));
            sb.append(' ').append(fixed2(ctm.getValue(2, 0))).append(' ').append(fixed2(ctm.getValue(2, 1))).append('\n');
        }
    }

    static String imageLocations(File file, String password)
    {
        PDDocument doc;
        try
        {
            doc = Loader.loadPDF(file, password);
        }
        catch (InvalidPasswordException e)
        {
            return "load-error: wrong-password\n";
        }
        catch (Throwable t)
        {
            return "load-error: " + classifyLoadError(t) + "\n";
        }
        try (doc)
        {
            ImageLocations engine = new ImageLocations();
            int number = 0;
            try
            {
                for (PDPage page : doc.getPages())
                {
                    number++;
                    if (number > 50)
                    {
                        break;
                    }
                    int start = engine.sb.length();
                    try
                    {
                        engine.process(number, page);
                    }
                    catch (Throwable t)
                    {
                        // what the page drew before it failed is dropped: the failure decides the page
                        engine.sb.setLength(start);
                        engine.sb.append("error ").append(number).append('\n');
                    }
                }
            }
            catch (Throwable t)
            {
                // the pages found so far count, like in the dump
            }
            return engine.sb.toString();
        }
        catch (Throwable t)
        {
            return "load-error: parse\n";
        }
    }

    static String fixed2(float f)
    {
        return String.format(java.util.Locale.ROOT, "%.2f", f);
    }

    private static final int MAX_IMAGE_PIXELS = 360000;
    private static final int MAX_IMAGES_PER_PAGE = 24;

    /**
     * Writes PDImageXObject.getImage() of every image XObject in the resources of each page as
     * p&lt;page&gt;-&lt;index&gt;.png (the page from 1, the index from 0 over the images of that page, in the order of the
     * resource dictionary) into outDir, and lists them. Images of more than MAX_IMAGE_PIXELS pixels are left out.
     */
    static String images(File file, File outDir, String password) throws Exception
    {
        StringBuilder sb = new StringBuilder();
        outDir.mkdirs();
        try (PDDocument doc = Loader.loadPDF(file, password))
        {
            int pageNumber = 0;
            for (PDPage page : doc.getPages())
            {
                pageNumber++;
                org.apache.pdfbox.pdmodel.PDResources resources = page.getResources();
                if (resources == null)
                {
                    continue;
                }
                int index = 0;
                for (COSName name : resources.getXObjectNames())
                {
                    org.apache.pdfbox.pdmodel.graphics.PDXObject xobject;
                    try
                    {
                        xobject = resources.getXObject(name);
                    }
                    catch (Throwable t)
                    {
                        continue;
                    }
                    if (!(xobject instanceof org.apache.pdfbox.pdmodel.graphics.image.PDImageXObject))
                    {
                        continue;
                    }
                    if (index >= MAX_IMAGES_PER_PAGE)
                    {
                        break;
                    }
                    org.apache.pdfbox.pdmodel.graphics.image.PDImageXObject image =
                            (org.apache.pdfbox.pdmodel.graphics.image.PDImageXObject) xobject;
                    String label = "p" + pageNumber + "-" + index;
                    index++;
                    String filters = String.valueOf(image.getStream().getFilters());
                    String size = image.getWidth() + "x" + image.getHeight() + " bpc=" + image.getBitsPerComponent();
                    try
                    {
                        size += " cs=" + image.getColorSpace().getName();
                    }
                    catch (Throwable t)
                    {
                        size += " cs=?";
                    }
                    if ((long) image.getWidth() * image.getHeight() > MAX_IMAGE_PIXELS)
                    {
                        sb.append(label).append('\t').append(name.getName()).append('\t').append(size).append('\t')
                                .append(filters).append("\tskipped: large\n");
                        continue;
                    }
                    try
                    {
                        java.awt.image.BufferedImage bim = image.getImage();
                        javax.imageio.ImageIO.write(bim, "png", new File(outDir, label + ".png"));
                        sb.append(label).append('\t').append(name.getName()).append('\t').append(size).append('\t')
                                .append(filters).append("\tok type=").append(bim.getType()).append('\n');
                    }
                    catch (Throwable t)
                    {
                        sb.append(label).append('\t').append(name.getName()).append('\t').append(size).append('\t')
                                .append(filters).append("\terror: ").append(t.getClass().getSimpleName()).append('\n');
                    }
                }
            }
        }
        return sb.toString();
    }

    static String positions(File file, String password)
    {
        PDDocument doc;
        try
        {
            doc = Loader.loadPDF(file, password);
        }
        catch (InvalidPasswordException e)
        {
            return "load-error: wrong-password\n";
        }
        catch (Throwable t)
        {
            return "load-error: " + classifyLoadError(t) + "\n";
        }
        try (doc)
        {
            int pageCount = 0;
            try
            {
                for (PDPage p : doc.getPages())
                {
                    pageCount++;
                }
            }
            catch (Throwable t)
            {
                // the pages found so far count, like in the dump
            }
            PositionStripper stripper = new PositionStripper();
            stripper.setSortByPosition(true);
            stripper.setStartPage(1);
            stripper.setEndPage(Math.min(pageCount, 50));
            try
            {
                stripper.getText(doc);
            }
            catch (Throwable t)
            {
                stripper.sb.append("error\n");
            }
            return stripper.sb.toString();
        }
        catch (Throwable t)
        {
            return "load-error: parse\n";
        }
    }

    // ---------------------------------------------------------- font widths

    static String fontWidths(File file) throws Exception
    {
        String name = file.getName().toLowerCase();
        TreeMap<String, String> widths = new TreeMap<>();
        if (name.endsWith(".pfb"))
        {
            Type1Font font = Type1Font.createWithPFB(java.nio.file.Files.readAllBytes(file.toPath()));
            for (String glyph : font.getCharStringsDict().keySet())
            {
                widths.put(glyph, num(font.getWidth(glyph)));
            }
        }
        else if (name.endsWith(".otf"))
        {
            try (OpenTypeFont font = new OTFParser().parse(new RandomAccessReadBufferedFile(file)))
            {
                if (font.isPostScript())
                {
                    CFFFont cff = font.getCFF().getFont();
                    int n = cff.getNumCharStrings();
                    for (int gid = 0; gid < n; gid++)
                    {
                        widths.put("gid" + gid, Integer.toString(cff.getType2CharString(gid).getWidth()));
                    }
                }
                else
                {
                    ttfWidths(font, widths);
                }
            }
        }
        else
        {
            try (TrueTypeFont font = new TTFParser().parse(new RandomAccessReadBufferedFile(file)))
            {
                ttfWidths(font, widths);
            }
        }
        StringBuilder sb = new StringBuilder();
        for (Map.Entry<String, String> e : widths.entrySet())
        {
            sb.append(e.getKey()).append(' ').append(e.getValue()).append('\n');
        }
        return sb.toString();
    }

    // ---------------------------------------------------------- glyph paths

    private static final int PATH_GLYPH_LIMIT = 300;

    static String glyphPaths(File file) throws Exception
    {
        String name = file.getName().toLowerCase();
        TreeMap<String, String> paths = new TreeMap<>();
        if (name.endsWith(".pfb"))
        {
            Type1Font font = Type1Font.createWithPFB(java.nio.file.Files.readAllBytes(file.toPath()));
            TreeMap<String, Boolean> glyphs = new TreeMap<>();
            for (String glyph : font.getCharStringsDict().keySet())
            {
                glyphs.put(glyph, Boolean.TRUE);
            }
            int count = 0;
            for (String glyph : glyphs.keySet())
            {
                if (count++ >= PATH_GLYPH_LIMIT)
                {
                    break;
                }
                try
                {
                    putPath(paths, glyph, font.getPath(glyph));
                }
                catch (Exception e)
                {
                    // left out
                }
            }
        }
        else if (name.endsWith(".otf"))
        {
            try (OpenTypeFont font = new OTFParser().parse(new RandomAccessReadBufferedFile(file)))
            {
                CFFFont cff = font.getCFF().getFont();
                int n = Math.min(cff.getNumCharStrings(), PATH_GLYPH_LIMIT);
                for (int gid = 0; gid < n; gid++)
                {
                    try
                    {
                        if (cff instanceof CFFCIDFont)
                        {
                            CFFCIDFont cid = (CFFCIDFont) cff;
                            int cidValue = cid.getCharset().getCIDForGID(gid);
                            putPath(paths, "cid" + cidValue, cid.getType2CharString(cidValue).getPath());
                        }
                        else
                        {
                            putPath(paths, "gid" + gid, ((CFFType1Font) cff).getType2CharString(gid).getPath());
                        }
                    }
                    catch (Exception e)
                    {
                        // left out
                    }
                }
            }
        }
        else if (name.endsWith(".ttf"))
        {
            try (TrueTypeFont font = new TTFParser().parse(new RandomAccessReadBufferedFile(file)))
            {
                GlyphTable glyf = font.getGlyph();
                int n = Math.min(font.getNumberOfGlyphs(), PATH_GLYPH_LIMIT);
                for (int gid = 0; gid < n; gid++)
                {
                    try
                    {
                        putPath(paths, "gid" + gid, glyf.getGlyph(gid).getPath());
                    }
                    catch (Exception e)
                    {
                        // left out
                    }
                }
            }
        }
        else
        {
            throw new IOException("Glyph paths are written for Type 1, CFF and TrueType fonts only");
        }
        StringBuilder sb = new StringBuilder();
        for (Map.Entry<String, String> e : paths.entrySet())
        {
            sb.append(e.getKey()).append(e.getValue()).append('\n');
        }
        return sb.toString();
    }

    // The normalized path of every code of a range for the font /FontName of the first page: one line
    // "<code> <1 when hasGlyph, else 0> <commands>" per code, "!" instead of the commands when PDFBox fails on the code
    static String pdfGlyphPaths(File file, String fontName, String range) throws Exception
    {
        String[] bounds = range.split("-");
        int first = Integer.parseInt(bounds[0]);
        int last = Integer.parseInt(bounds[1]);
        StringBuilder sb = new StringBuilder();
        try (PDDocument document = Loader.loadPDF(file))
        {
            PDResources resources = document.getPage(0).getResources();
            PDFont font = resources.getFont(COSName.getPDFName(fontName));
            if (!(font instanceof PDVectorFont))
            {
                throw new IOException("Font " + fontName + " is not a vector font");
            }
            PDVectorFont vectorFont = (PDVectorFont) font;
            for (int code = first; code <= last; code++)
            {
                String commands;
                try
                {
                    commands = pathText(vectorFont.getNormalizedPath(code));
                }
                catch (Exception e)
                {
                    commands = " !";
                }
                boolean has;
                try
                {
                    has = vectorFont.hasGlyph(code);
                }
                catch (Exception e)
                {
                    has = false;
                }
                sb.append(code).append(' ').append(has ? '1' : '0').append(commands).append('\n');
            }
        }
        return sb.toString();
    }

    // A glyph whose charstring PDFBox cannot turn into a path is left out of the file
    static void putPath(TreeMap<String, String> paths, String key, GeneralPath path)
    {
        paths.put(key, pathText(path));
    }

    static String pathText(GeneralPath path)
    {
        StringBuilder sb = new StringBuilder();
        float[] c = new float[6];
        for (PathIterator it = path.getPathIterator(null); !it.isDone(); it.next())
        {
            switch (it.currentSegment(c))
            {
            case PathIterator.SEG_MOVETO:
                sb.append(" M ").append(num(c[0])).append(' ').append(num(c[1]));
                break;
            case PathIterator.SEG_LINETO:
                sb.append(" L ").append(num(c[0])).append(' ').append(num(c[1]));
                break;
            case PathIterator.SEG_QUADTO:
                sb.append(" Q ").append(num(c[0])).append(' ').append(num(c[1])).append(' ')
                        .append(num(c[2])).append(' ').append(num(c[3]));
                break;
            case PathIterator.SEG_CUBICTO:
                sb.append(" C ").append(num(c[0])).append(' ').append(num(c[1])).append(' ')
                        .append(num(c[2])).append(' ').append(num(c[3])).append(' ')
                        .append(num(c[4])).append(' ').append(num(c[5]));
                break;
            default:
                sb.append(" Z");
                break;
            }
        }
        return sb.toString();
    }

    static void ttfWidths(TrueTypeFont font, TreeMap<String, String> widths) throws IOException
    {
        int n = font.getNumberOfGlyphs();
        for (int gid = 0; gid < n; gid++)
        {
            widths.put("gid" + gid, Integer.toString(font.getAdvanceWidth(gid)));
        }
    }

    // ------------------------------------------------------------ helpers

    static String num(float f)
    {
        if (Float.isNaN(f) || Float.isInfinite(f))
        {
            return Float.toString(f);
        }
        BigDecimal bd = new BigDecimal(Float.toString(f)).setScale(4, RoundingMode.HALF_UP);
        if (bd.signum() == 0)
        {
            return "0";
        }
        return bd.stripTrailingZeros().toPlainString();
    }

    static String rect(PDRectangle r)
    {
        return "[" + num(r.getLowerLeftX()) + " " + num(r.getLowerLeftY()) + " " + num(r.getUpperRightX())
                + " " + num(r.getUpperRightY()) + "]";
    }

    /** Name text: bytes outside 0x21..0x7E and the PDF delimiters/# become #XX of the UTF-8 bytes. */
    static String nameText(String name)
    {
        StringBuilder sb = new StringBuilder();
        for (byte by : name.getBytes(StandardCharsets.UTF_8))
        {
            int c = by & 0xFF;
            if (c < 0x21 || c > 0x7E || "#()<>[]{}/%".indexOf(c) >= 0)
            {
                sb.append('#').append(String.format("%02X", c));
            }
            else
            {
                sb.append((char) c);
            }
        }
        return sb.toString();
    }

    /** Text value: backslash, LF, CR, TAB and other control characters are escaped; rest verbatim. */
    static String escapeText(String s)
    {
        if (s == null)
        {
            return "";
        }
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < s.length(); i++)
        {
            char c = s.charAt(i);
            switch (c)
            {
            case '\\':
                sb.append("\\\\");
                break;
            case '\n':
                sb.append("\\n");
                break;
            case '\r':
                sb.append("\\r");
                break;
            case '\t':
                sb.append("\\t");
                break;
            default:
                if (c < 0x20 || c == 0x7F)
                {
                    sb.append(String.format("\\x%02X", (int) c));
                }
                else
                {
                    sb.append(c);
                }
            }
        }
        return sb.toString();
    }

    static String hex(byte[] data)
    {
        char[] digits = "0123456789abcdef".toCharArray();
        char[] out = new char[data.length * 2];
        for (int i = 0; i < data.length; i++)
        {
            out[2 * i] = digits[(data[i] >> 4) & 0xF];
            out[2 * i + 1] = digits[data[i] & 0xF];
        }
        return new String(out);
    }

    // ------------------------------------------------- base file / encryption

    static final String XMP = "<?xpacket begin=\"﻿\" id=\"W5M0MpCehiHzreSzNTczkc9d\"?>\n"
            + "<x:xmpmeta xmlns:x=\"adobe:ns:meta/\"><rdf:RDF xmlns:rdf=\"http://www.w3.org/1999/02/22-rdf-syntax-ns#\">"
            + "<rdf:Description rdf:about=\"\" xmlns:dc=\"http://purl.org/dc/elements/1.1/\">"
            + "<dc:title><rdf:Alt><rdf:li xml:lang=\"x-default\">Pdf4D encrypted base</rdf:li></rdf:Alt></dc:title>"
            + "</rdf:Description></rdf:RDF></x:xmpmeta>\n<?xpacket end=\"w\"?>";

    /** Builds the small unencrypted base file used for the encrypted variants. */
    static void prepareBase(File out) throws IOException
    {
        try (PDDocument doc = new PDDocument())
        {
            for (int i = 1; i <= 2; i++)
            {
                PDPage page = new PDPage(PDRectangle.A4);
                doc.addPage(page);
                try (PDPageContentStream cs = new PDPageContentStream(doc, page))
                {
                    cs.beginText();
                    cs.setFont(new PDType1Font(Standard14Fonts.FontName.HELVETICA), 12);
                    cs.newLineAtOffset(72, 720);
                    cs.showText("Pdf4D encrypted base, page " + i);
                    cs.endText();
                }
            }
            PDDocumentInformation info = new PDDocumentInformation();
            info.setTitle("Pdf4D encrypted base");
            info.setAuthor("Tëst Åuthor");
            info.setProducer("Pdf4D test generator");
            info.setCreationDate(new GregorianCalendar(TimeZone.getTimeZone("GMT+01:00")) {
                {
                    clear();
                    set(2024, Calendar.JANUARY, 2, 3, 4, 5);
                }
            });
            doc.setDocumentInformation(info);
            PDMetadata md = new PDMetadata(doc);
            md.importXMPMetadata(XMP.getBytes(StandardCharsets.UTF_8));
            doc.getDocumentCatalog().setMetadata(md);
            doc.save(out);
        }
    }

    /** Standard security handler that leaves the XMP metadata stream unencrypted (EncryptMetadata false). */
    static class NoMetadataHandler
            extends org.apache.pdfbox.pdmodel.encryption.SecurityHandler<StandardProtectionPolicy>
    {
        private final StandardSecurityHandler inner;

        NoMetadataHandler(StandardProtectionPolicy policy)
        {
            super(policy);
            inner = new StandardSecurityHandler(policy);
        }

        @Override
        public void prepareForDecryption(PDEncryption encryption, COSArray ids,
                org.apache.pdfbox.pdmodel.encryption.DecryptionMaterial material) throws IOException
        {
            throw new IOException("not supported");
        }

        @Override
        public void prepareDocumentForEncryption(PDDocument document) throws IOException
        {
            inner.prepareDocumentForEncryption(document);
            setKeyLength(inner.getKeyLength());
            setAES(true);
            setEncryptionKey(inner.getEncryptionKey());
            setStreamFilterName(COSName.STD_CF);
            setStringFilterName(COSName.STD_CF);
            PDEncryption enc = document.getEncryption();
            enc.getCOSObject().setBoolean(COSName.ENCRYPT_META_DATA, false);
            try
            {
                // Perms byte 8 states whether metadata is encrypted: 'T' -> 'F'. Single block, zero IV == ECB.
                SecretKeySpec key = new SecretKeySpec(getEncryptionKey(), "AES");
                Cipher c = Cipher.getInstance("AES/ECB/NoPadding");
                c.init(Cipher.DECRYPT_MODE, key);
                byte[] perms = c.doFinal(enc.getPerms());
                perms[8] = 'F';
                c.init(Cipher.ENCRYPT_MODE, key);
                enc.setPerms(c.doFinal(perms));
            }
            catch (java.security.GeneralSecurityException e)
            {
                throw new IOException(e);
            }
        }

        @Override
        public void encryptStream(COSStream stream, long objNum, int genNum) throws IOException
        {
            if (COSName.METADATA.equals(stream.getCOSName(COSName.TYPE)))
            {
                return;
            }
            super.encryptStream(stream, objNum, genNum);
        }
    }

    static void encrypt(File in, File out, String user, String owner, String alg, boolean noMeta)
            throws IOException
    {
        try (PDDocument doc = Loader.loadPDF(in))
        {
            AccessPermission ap = new AccessPermission();
            int keyLength;
            boolean aes;
            switch (alg)
            {
            case "rc4-40":
                keyLength = 40;
                aes = false;
                // R2 is only chosen when no revision 3 permission is set
                ap.setCanFillInForm(false);
                ap.setCanExtractForAccessibility(false);
                ap.setCanAssembleDocument(false);
                ap.setCanPrintFaithful(false);
                break;
            case "rc4-128":
                keyLength = 128;
                aes = false;
                break;
            case "aes-128":
                keyLength = 128;
                aes = true;
                break;
            case "aes-256":
                keyLength = 256;
                aes = true;
                break;
            default:
                throw new IllegalArgumentException("unknown algorithm " + alg);
            }
            StandardProtectionPolicy policy = new StandardProtectionPolicy(owner, user, ap);
            policy.setEncryptionKeyLength(keyLength);
            policy.setPreferAES(aes);
            if (noMeta)
            {
                if (keyLength != 256)
                {
                    throw new IllegalArgumentException("--nometa is only supported for aes-256");
                }
                if (!doc.isEncrypted())
                {
                    doc.setEncryptionDictionary(new PDEncryption());
                }
                @SuppressWarnings({"unchecked", "rawtypes"}) org.apache.pdfbox.pdmodel.encryption.SecurityHandler<org.apache.pdfbox.pdmodel.encryption.ProtectionPolicy> h = (org.apache.pdfbox.pdmodel.encryption.SecurityHandler) new NoMetadataHandler(policy);
                doc.getEncryption().setSecurityHandler(h);
            }
            else
            {
                doc.protect(policy);
            }
            doc.save(out);
        }
    }

    /**
     * Evaluates PDF functions. The spec file holds blocks that start with a "case: name" line and have the keys type, domain,
     * range, size, bps, encode, decode, samples (hex), c0, c1, n, bounds, code (type 4), sub2 (type 3: "c0 | c1 | n" of a type 2
     * function, once per function) and one "in: x y ..." line per evaluation. The output repeats every line, with " out: ..."
     * behind each "in:" line; "out: !" is an evaluation that PDFBox fails on, and "create: !" a function that PDFBox cannot make.
     */
    private static String functionCases(File spec) throws IOException
    {
        StringBuilder sb = new StringBuilder();
        List<String> lines = java.nio.file.Files.readAllLines(spec.toPath(), StandardCharsets.UTF_8);
        PDFunction function = null;
        Map<String, String> keys = new java.util.HashMap<>();
        List<String> sub2 = new ArrayList<>();
        boolean created = false;
        for (String line : lines)
        {
            line = line.trim();
            if (line.isEmpty() || line.startsWith("#"))
            {
                sb.append(line).append('\n');
                continue;
            }
            int colon = line.indexOf(':');
            String key = line.substring(0, colon).trim();
            String value = line.substring(colon + 1).trim();
            if (key.equals("case"))
            {
                keys = new java.util.HashMap<>();
                sub2 = new ArrayList<>();
                function = null;
                created = false;
                sb.append(line).append('\n');
            }
            else if (key.equals("in"))
            {
                if (!created)
                {
                    created = true;
                    try
                    {
                        function = buildFunction(keys, sub2);
                    }
                    catch (Throwable t)
                    {
                        function = null;
                        sb.append("create: !\n");
                    }
                }
                sb.append("in: ").append(value).append(" out:");
                try
                {
                    String[] parts = value.isEmpty() ? new String[0] : value.split("\\s+");
                    float[] input = new float[parts.length];
                    for (int i = 0; i < parts.length; i++)
                    {
                        input[i] = Float.parseFloat(parts[i]);
                    }
                    float[] result = function.eval(input);
                    for (float f : result)
                    {
                        sb.append(' ').append(f);
                    }
                }
                catch (Throwable t)
                {
                    sb.append(" !");
                }
                sb.append('\n');
            }
            else
            {
                if (key.equals("sub2"))
                {
                    sub2.add(value);
                }
                else
                {
                    keys.put(key, value);
                }
                sb.append(line).append('\n');
            }
        }
        return sb.toString();
    }

    /**
     * Loads the colour space of a profile the way PDFBox does: DeviceCMYK is the CGATS001Compat-v2-micro.icc of PDFBox,
     * anything else is an ICC file. intent >= 0 overwrites the rendering intent of the header (to find out which table
     * the Java colour management uses).
     */
    private static ICC_ColorSpace loadColorSpace(String profile, int intent) throws IOException
    {
        byte[] data;
        if (profile.equals("DeviceCMYK"))
        {
            try (InputStream is = org.apache.pdfbox.pdmodel.graphics.color.PDDeviceCMYK.class.getResourceAsStream(
                    "/org/apache/pdfbox/resources/icc/CGATS001Compat-v2-micro.icc"))
            {
                data = is.readAllBytes();
            }
        }
        else
        {
            data = java.nio.file.Files.readAllBytes(new File(profile).toPath());
        }
        if (intent >= 0)
        {
            data[64] = 0;
            data[65] = 0;
            data[66] = 0;
            data[67] = (byte) intent;
        }
        return new ICC_ColorSpace(ICC_Profile.getInstance(data));
    }

    /**
     * Converts device colours to sRGB with ICC_ColorSpace.toRGB. The spec file holds "profile: file.icc" or
     * "profile: DeviceCMYK" (optionally "intent: n" behind it) and one "in: c1 c2 ..." line per colour. The output repeats
     * every line, with " out: r g b" behind each "in:" line ("out: !" when Java fails).
     */
    private static String colorCases(File spec) throws IOException
    {
        StringBuilder sb = new StringBuilder();
        String profile = null;
        int intent = -1;
        ICC_ColorSpace space = null;
        for (String line : java.nio.file.Files.readAllLines(spec.toPath(), StandardCharsets.UTF_8))
        {
            line = line.trim();
            if (line.isEmpty() || line.startsWith("#"))
            {
                sb.append(line).append('\n');
                continue;
            }
            int colon = line.indexOf(':');
            String key = line.substring(0, colon).trim();
            String value = line.substring(colon + 1).trim();
            if (key.equals("profile"))
            {
                profile = value;
                intent = -1;
                space = null;
                sb.append(line).append('\n');
            }
            else if (key.equals("intent"))
            {
                intent = Integer.parseInt(value);
                space = null;
                sb.append(line).append('\n');
            }
            else if (key.equals("in"))
            {
                sb.append("in: ").append(value).append(" out:");
                try
                {
                    if (space == null)
                    {
                        space = loadColorSpace(profile, intent);
                    }
                    String[] parts = value.split("\\s+");
                    float[] input = new float[parts.length];
                    for (int i = 0; i < parts.length; i++)
                    {
                        input[i] = Float.parseFloat(parts[i]);
                    }
                    for (float f : space.toRGB(input))
                    {
                        sb.append(' ').append(f);
                    }
                }
                catch (Throwable t)
                {
                    sb.append(" !");
                }
                sb.append('\n');
            }
            else
            {
                sb.append(line).append('\n');
            }
        }
        return sb.toString();
    }

    /**
     * The colour spaces of the resources of page 1 of a PDF file: "pdf: file", "space: resource name", then
     * "in: c1 c2 ..." (toRGB) and "img: components b1 b2 ..." (toRGBImage of a raster of one row of 8-bit samples).
     */
    private static String colorPdfCases(File spec) throws IOException
    {
        StringBuilder sb = new StringBuilder();
        PDDocument doc = null;
        PDResources resources = null;
        org.apache.pdfbox.pdmodel.graphics.color.PDColorSpace space = null;
        try
        {
            for (String line : java.nio.file.Files.readAllLines(spec.toPath(), StandardCharsets.UTF_8))
            {
                line = line.trim();
                if (line.isEmpty() || line.startsWith("#"))
                {
                    sb.append(line).append('\n');
                    continue;
                }
                int colon = line.indexOf(':');
                String key = line.substring(0, colon).trim();
                String value = line.substring(colon + 1).trim();
                if (key.equals("pdf"))
                {
                    if (doc != null)
                    {
                        doc.close();
                    }
                    doc = Loader.loadPDF(new File(value));
                    resources = doc.getPage(0).getResources();
                    sb.append(line).append('\n');
                }
                else if (key.equals("space"))
                {
                    sb.append(line).append('\n');
                    try
                    {
                        space = resources.getColorSpace(COSName.getPDFName(value));
                    }
                    catch (Throwable t)
                    {
                        space = null;
                    }
                }
                else if (key.equals("in") || key.equals("img"))
                {
                    sb.append(key).append(": ").append(value).append(" out:");
                    try
                    {
                        String[] parts = value.split("\\s+");
                        if (key.equals("in"))
                        {
                            float[] input = new float[parts.length];
                            for (int i = 0; i < parts.length; i++)
                            {
                                input[i] = Float.parseFloat(parts[i]);
                            }
                            for (float f : space.toRGB(input))
                            {
                                sb.append(' ').append(f);
                            }
                        }
                        else
                        {
                            int components = Integer.parseInt(parts[0]);
                            int width = (parts.length - 1) / components;
                            java.awt.image.WritableRaster raster = java.awt.image.Raster.createBandedRaster(
                                    java.awt.image.DataBuffer.TYPE_BYTE, width, 1, components, new java.awt.Point(0, 0));
                            int[] pixel = new int[components];
                            for (int x = 0; x < width; x++)
                            {
                                for (int c = 0; c < components; c++)
                                {
                                    pixel[c] = Integer.parseInt(parts[1 + x * components + c]);
                                }
                                raster.setPixel(x, 0, pixel);
                            }
                            java.awt.image.BufferedImage image = space.toRGBImage(raster);
                            int[] rgb = null;
                            for (int x = 0; x < width; x++)
                            {
                                rgb = image.getRaster().getPixel(x, 0, rgb);
                                sb.append(' ').append(rgb[0]).append(' ').append(rgb[1]).append(' ').append(rgb[2]);
                            }
                        }
                    }
                    catch (Throwable t)
                    {
                        sb.append(" !");
                    }
                    sb.append('\n');
                }
                else
                {
                    sb.append(line).append('\n');
                }
            }
        }
        finally
        {
            if (doc != null)
            {
                doc.close();
            }
        }
        return sb.toString();
    }

    private static COSArray functionArray(String text)
    {
        COSArray array = new COSArray();
        for (String part : text.trim().split("\\s+"))
        {
            if (part.isEmpty())
            {
                continue;
            }
            array.add(part.matches("-?\\d+") ? COSInteger.get(Long.parseLong(part)) : new COSFloat(Float.parseFloat(part)));
        }
        return array;
    }

    private static PDFunction buildFunction(Map<String, String> keys, List<String> sub2) throws IOException
    {
        int type = Integer.parseInt(keys.get("type"));
        COSDictionary dictionary = type == 0 || type == 4 ? new COSStream() : new COSDictionary();
        dictionary.setInt(COSName.FUNCTION_TYPE, type);
        putFunctionArray(dictionary, COSName.DOMAIN, keys.get("domain"));
        putFunctionArray(dictionary, COSName.RANGE, keys.get("range"));
        putFunctionArray(dictionary, COSName.SIZE, keys.get("size"));
        putFunctionArray(dictionary, COSName.ENCODE, keys.get("encode"));
        putFunctionArray(dictionary, COSName.DECODE, keys.get("decode"));
        putFunctionArray(dictionary, COSName.C0, keys.get("c0"));
        putFunctionArray(dictionary, COSName.C1, keys.get("c1"));
        putFunctionArray(dictionary, COSName.BOUNDS, keys.get("bounds"));
        if (keys.containsKey("n"))
        {
            dictionary.setItem(COSName.N, functionArray(keys.get("n")).get(0));
        }
        if (keys.containsKey("bps"))
        {
            dictionary.setInt(COSName.BITS_PER_SAMPLE, Integer.parseInt(keys.get("bps")));
        }
        if (type == 3)
        {
            COSArray functions = new COSArray();
            for (String sub : sub2)
            {
                String[] parts = sub.split("\\|");
                COSDictionary child = new COSDictionary();
                child.setInt(COSName.FUNCTION_TYPE, 2);
                child.setItem(COSName.DOMAIN, functionArray("0 1"));
                child.setItem(COSName.C0, functionArray(parts[0]));
                child.setItem(COSName.C1, functionArray(parts[1]));
                child.setItem(COSName.N, functionArray(parts[2]).get(0));
                functions.add(child);
            }
            dictionary.setItem(COSName.FUNCTIONS, functions);
        }
        if (type == 0 || type == 4)
        {
            byte[] data;
            if (type == 4)
            {
                data = keys.get("code").replace("\\n", "\n").getBytes(StandardCharsets.ISO_8859_1);
            }
            else
            {
                String hex = keys.getOrDefault("samples", "").replace(" ", "");
                data = new byte[hex.length() / 2];
                for (int i = 0; i < data.length; i++)
                {
                    data[i] = (byte) Integer.parseInt(hex.substring(2 * i, 2 * i + 2), 16);
                }
            }
            try (java.io.OutputStream os = ((COSStream) dictionary).createOutputStream())
            {
                os.write(data);
            }
        }
        return PDFunction.create(dictionary);
    }

    private static void putFunctionArray(COSDictionary dictionary, COSName name, String text)
    {
        if (text != null)
        {
            dictionary.setItem(name, functionArray(text));
        }
    }

    // ------------------------------------------------------------------ signatures

    /**
     * Writes the signed test files of tests/reference/signatures/pdf. The signature is no real CMS object: the
     * SignatureInterface gives a fixed text and the SHA-256 of the signed bytes, because the read side does not verify.
     *   unsigned-field.pdf        a signature field without /V
     *   signed.pdf                one signature, classic xref table, the signature covers the whole file
     *   signed-compressed.pdf     the base is saved with object streams and an xref stream, then signed
     *   signed-then-updated.pdf   signed.pdf with an incremental update of /Info after the signature
     *   signed-twice.pdf          signed.pdf signed a second time: the first signature no longer covers the file
     *   signed-encrypted.pdf      AES-128 with an empty user password, then signed
     */
    static void makeSigned(File dir) throws IOException
    {
        dir.mkdirs();
        File work = new File(dir, "work");
        work.mkdirs();
        try
        {
            File plain = new File(work, "plain.pdf");
            File plainCompressed = new File(work, "plain-compressed.pdf");
            File plainEncrypted = new File(work, "plain-encrypted.pdf");
            makeSignatureBase(plain, false, false);
            makeSignatureBase(plainCompressed, true, false);
            makeSignatureBase(new File(dir, "unsigned-field.pdf"), false, true);
            encrypt(plain, plainEncrypted, "", "owner", "aes-128", false);

            File signed = new File(dir, "signed.pdf");
            sign(plain, "", signed, "First signer", 1);
            sign(plainCompressed, "", new File(dir, "signed-compressed.pdf"), "Compressed signer", 2);
            sign(plainEncrypted, "", new File(dir, "signed-encrypted.pdf"), "Encrypted signer", 3);
            sign(signed, "", new File(dir, "signed-twice.pdf"), "Second signer", 4);
            updateInfo(signed, new File(dir, "signed-then-updated.pdf"));
        }
        finally
        {
            for (File f : work.listFiles())
            {
                f.delete();
            }
            work.delete();
        }
    }

    static void makeSignatureBase(File out, boolean compressed, boolean emptySignatureField) throws IOException
    {
        try (PDDocument doc = new PDDocument())
        {
            PDPage page = new PDPage(PDRectangle.A4);
            doc.addPage(page);
            try (PDPageContentStream cs = new PDPageContentStream(doc, page))
            {
                cs.beginText();
                cs.setFont(new PDType1Font(Standard14Fonts.FontName.HELVETICA), 12);
                cs.newLineAtOffset(72, 720);
                cs.showText("Pdf4D signature test");
                cs.endText();
            }
            PDDocumentInformation info = new PDDocumentInformation();
            info.setTitle("Pdf4D signature test");
            doc.setDocumentInformation(info);
            if (emptySignatureField)
            {
                PDAcroForm form = new PDAcroForm(doc);
                doc.getDocumentCatalog().setAcroForm(form);
                PDSignatureField field = new PDSignatureField(form);
                field.setPartialName("Approval");
                PDAnnotationWidget widget = field.getWidgets().get(0);
                widget.setRectangle(new PDRectangle(72, 72, 200, 50));
                widget.setPage(page);
                page.getAnnotations().add(widget);
                form.getFields().add(field);
            }
            doc.save(out, compressed ? CompressParameters.DEFAULT_COMPRESSION : CompressParameters.NO_COMPRESSION);
        }
    }

    static void sign(File in, String password, File out, String signer, int minute) throws IOException
    {
        try (PDDocument doc = Loader.loadPDF(in, password);
                SignatureOptions options = new SignatureOptions())
        {
            PDSignature signature = new PDSignature();
            signature.setFilter(PDSignature.FILTER_ADOBE_PPKLITE);
            signature.setSubFilter(PDSignature.SUBFILTER_ADBE_PKCS7_DETACHED);
            signature.setName(signer);
            signature.setReason("Pdf4D test (" + signer + ")");
            signature.setLocation("Hengelo");
            signature.setContactInfo("test@example.com");
            GregorianCalendar date = new GregorianCalendar(TimeZone.getTimeZone("GMT+02:00"));
            date.clear();
            date.set(2026, Calendar.MARCH, 4, 10, minute, 30);
            signature.setSignDate(date);
            options.setPreferredSignatureSize(2048);
            doc.addSignature(signature, content -> {
                try
                {
                    MessageDigest digest = MessageDigest.getInstance("SHA-256");
                    byte[] buffer = new byte[8192];
                    int count;
                    while ((count = content.read(buffer)) != -1)
                    {
                        digest.update(buffer, 0, count);
                    }
                    ByteArrayOutputStream result = new ByteArrayOutputStream();
                    result.write("PDF4D-TEST-SIGNATURE".getBytes(StandardCharsets.US_ASCII));
                    result.write(digest.digest());
                    return result.toByteArray();
                }
                catch (java.security.NoSuchAlgorithmException e)
                {
                    throw new IOException(e);
                }
            }, options);
            try (java.io.FileOutputStream stream = new java.io.FileOutputStream(out))
            {
                doc.saveIncremental(stream);
            }
        }
    }

    static void updateInfo(File in, File out) throws IOException
    {
        try (PDDocument doc = Loader.loadPDF(in))
        {
            PDDocumentInformation info = doc.getDocumentInformation();
            info.setTitle("Pdf4D signature test, updated after signing");
            java.util.Set<COSDictionary> changed = new java.util.HashSet<>();
            changed.add(info.getCOSObject());
            try (java.io.FileOutputStream stream = new java.io.FileOutputStream(out))
            {
                doc.saveIncremental(stream, changed);
            }
        }
    }

    /**
     * The signature fields of PDDocument.getSignatureFields (field tree order). An unsigned field gives
     * "unsigned: name"; a signed field "signature: name | filter | subfilter | name | reason | location | contact
     * info | /M as ISO 8601 | byte range | length and SHA-256 of getContents() | covers or partial", where covers is the
     * check of the PDFBox examples (four values, starting at 0, byteRange[2] + byteRange[3] = file length). The last
     * line is the size of getSignatureDictionaries.
     */
    static String signatures(File file, String password) throws Exception
    {
        StringBuilder sb = new StringBuilder();
        long fileLength = file.length();
        try (PDDocument doc = Loader.loadPDF(file, password))
        {
            for (PDSignatureField field : doc.getSignatureFields())
            {
                String name = escapeText(field.getFullyQualifiedName());
                PDSignature signature = field.getSignature();
                if (signature == null)
                {
                    sb.append("unsigned: ").append(name).append('\n');
                    continue;
                }
                int[] range = signature.getByteRange();
                StringBuilder rangeText = new StringBuilder();
                for (int value : range)
                {
                    if (rangeText.length() > 0)
                    {
                        rangeText.append(' ');
                    }
                    rangeText.append(value);
                }
                boolean covers = range.length == 4 && range[0] == 0 && (long) range[2] + range[3] == fileLength;
                Calendar date = signature.getSignDate();
                byte[] contents = signature.getContents();
                sb.append("signature: ").append(name)
                        .append(" | ").append(escapeText(signature.getFilter()))
                        .append(" | ").append(escapeText(signature.getSubFilter()))
                        .append(" | ").append(escapeText(signature.getName()))
                        .append(" | ").append(escapeText(signature.getReason()))
                        .append(" | ").append(escapeText(signature.getLocation()))
                        .append(" | ").append(escapeText(signature.getContactInfo()))
                        .append(" | ").append(date == null ? "" : DateConverter.toISO8601(date))
                        .append(" | ").append(rangeText)
                        .append(" | ").append(contents.length).append(' ')
                        .append(hex(MessageDigest.getInstance("SHA-256").digest(contents)))
                        .append(" | ").append(covers ? "covers" : "partial")
                        .append('\n');
            }
            sb.append("signed: ").append(doc.getSignatureDictionaries().size()).append('\n');
        }
        return sb.toString();
    }
}
