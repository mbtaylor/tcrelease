
import java.io.File;
import java.io.IOException;
import java.net.MalformedURLException;
import java.net.HttpURLConnection;
import java.net.URL;
import java.net.URLConnection;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;
import javax.xml.transform.Transformer;
import javax.xml.transform.TransformerException;
import javax.xml.transform.TransformerFactory;
import javax.xml.transform.sax.SAXResult;
import javax.xml.transform.stream.StreamSource;
import org.xml.sax.Attributes;
import org.xml.sax.InputSource;
import org.xml.sax.SAXException;
import org.xml.sax.helpers.DefaultHandler;

import junit.framework.TestSuite;
import junit.textui.TestRunner;
import uk.ac.starlink.util.TestCase;

public class DocsTest extends TestCase {

    public static final String SUN_DOC = "sun252.xml";
    File docdir;
    File destdir;

    public DocsTest( String name ) {
        super( name );
    }

    public void testValidity() throws SAXException, IOException {
        assertValidXML( new InputSource( new File( SUN_DOC )
                                        .toString() ) );
    }

    public void testLinks() 
            throws SAXException, IOException, MalformedURLException,
                   TransformerException {
        URL context = new File( "." ).toURL();
        Transformer trans =
            TransformerFactory.newInstance()
                 .newTransformer( new StreamSource( "toHTML1.xslt" ) );
        trans.setParameter( "JAVADOCS", "javadocs/" );
        trans.transform( new StreamSource( SUN_DOC ),
                         new SAXResult( new LinkChecker( context ) ) );
    }

 
    static class LinkChecker extends DefaultHandler {
        final URL context;
        int failures;

        LinkChecker( URL context ) {
            this.context = context;
        }

        public void startElement( String namespaceURI, String localName,
                                  String qName, Attributes atts ) 
                throws SAXException {
            if ( qName.equals( "a" ) ) {
                String href = atts.getValue( "href" );
                if ( href != null &&
                     ! href.startsWith( "#" ) &&
                     ! href.startsWith( "mailto:" ) ) {
                    try {
                        URL url = new URL( context, href );
                        URLConnection conn = url.openConnection();
                        conn.getInputStream().close();
                        if ( conn instanceof HttpURLConnection ) {
                            int response = ((HttpURLConnection) conn)
                                          .getResponseCode();
                            if ( response != HttpURLConnection.HTTP_OK ) {
                                System.out.println( "Response " + response + 
                                                    ": " + href );
                                failures++;
                            }
                        }
                    }
                    catch ( Exception e ) {
                        System.out.println( "Bad link: " + href );
                        failures++;
                    }
                }
            }
        }

        public void endDocument() throws SAXException {
            if ( failures > 0 ) {
                throw new SAXException( failures + " link resolution errors" );
            }
        }
    }

    public static TestSuite suite() {
        return new TestSuite( DocsTest.class );
    }
    public static void main( String[] args ) {
        TestRunner.run( suite() );
    }


}
