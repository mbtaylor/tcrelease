import java.io.File;
import java.io.IOException;
import java.net.MalformedURLException;
import java.net.HttpURLConnection;
import java.net.URL;
import java.net.URLConnection;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;
import javax.xml.transform.OutputKeys;
import javax.xml.transform.Transformer;
import javax.xml.transform.TransformerException;
import javax.xml.transform.TransformerFactory;
import javax.xml.transform.sax.SAXResult;
import javax.xml.transform.stream.StreamSource;
import org.xml.sax.Attributes;
import org.xml.sax.InputSource;
import org.xml.sax.SAXException;
import org.xml.sax.helpers.DefaultHandler;

public class CheckLinks {

    public static void main( String[] args ) 
            throws MalformedURLException, TransformerException {
        if ( args.length != 2 ) {
            System.err.println( "usage: CheckLinks stylesheet xmldoc" );
            System.exit( 1 );
        }
        String xslt = args[ 0 ];
        String xml = args[ 1 ];
        Transformer trans = TransformerFactory.newInstance()
                           .newTransformer( new StreamSource( xslt ) );
        trans.setOutputProperty( OutputKeys.METHOD, "xml" );
        URL context = new File( "." ).toURL();
        try {
            trans.transform( new StreamSource( xml ),
                             new SAXResult( new LinkChecker( context ) ) );
        }
        catch ( TransformerException e ) {
            System.err.println( e );
            System.exit( 1 );
        }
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
            if ( qName.equalsIgnoreCase( "a" ) ) {
                String href = atts.getValue( "href" );
                if ( href != null &&
                     ! href.startsWith( "#" ) &&
                     ! href.startsWith( "mailto:" ) ) {
                    checkURL( href );
                }

            }
            else if ( qName.equalsIgnoreCase( "img" ) ) {
                String src = atts.getValue( "src" );
                if ( src != null ) {
                    checkURL( src );
                }
            }
        }

        public void endDocument() throws SAXException {
            if ( failures > 0 ) {
                throw new SAXException( failures + " link resolution errors" );
            }
        }

        void checkURL( String href ) {
            try {
                URL url = new URL( context, href );
                URLConnection conn = url.openConnection();
                if ( conn instanceof HttpURLConnection ) {
                    HttpURLConnection hconn = (HttpURLConnection) conn;
                    hconn.setRequestMethod( "HEAD" );
                    int response = hconn.getResponseCode();
                    if ( response != HttpURLConnection.HTTP_OK ) {
                        System.out.println( "Response " + response +
                                            ": " + href );
                        failures++;
                    }
                    hconn.disconnect();
                }
                else {
                    conn.getInputStream().close();
                }
            }
            catch ( Exception e ) {
                System.out.println( "Bad link: " + href +"\t" );
                failures++;
            }
        }
    }

}
