import java.io.File;
import javax.xml.transform.Result;
import javax.xml.transform.Source;
import javax.xml.transform.Transformer;
import javax.xml.transform.TransformerException;
import javax.xml.transform.TransformerFactory;
import javax.xml.transform.stream.StreamSource;
import javax.xml.transform.stream.StreamResult;


/**
 * Performs XSLT transformation using Java's javax.xml.transform package.
 * At Sun's J2SE1.4 this is XAlan.
 *
 * @author   Mark Taylor (Starlink)
 */
public class XalanProc {
    public static void main( String[] args ) throws TransformerException {

        /* Check Arguments. */
        String usage = "Usage: XalanProc stylesheet [doc]\n";
        if ( args.length < 1 || args.length > 2 ) {
            System.err.println( usage );
            System.exit( 1 ); 
        }

        /* Get stylesheet source. */
        File stylesheet = new File( args[ 0 ] );
        if ( ! stylesheet.isFile() ) {
            System.err.println( "No stylesheet " + stylesheet );
            System.exit( 1 );
        }
        Source styleSrc = new StreamSource( stylesheet );
        
        /* Get document source. */
        Source docSrc;
        if ( args.length > 1 ) {
            docSrc = new StreamSource( args[ 1 ] );
        }
        else {
            docSrc = new StreamSource( System.in );
        }

        /* Do the transformation. */
        Result res = new StreamResult( System.out );
        Transformer trans = TransformerFactory
                           .newInstance()
                           .newTransformer( styleSrc );
        trans.transform( docSrc, res  );
    }
}
