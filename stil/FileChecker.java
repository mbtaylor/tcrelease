
import java.io.File;

public class FileChecker {

    private static long getFileSize( String loc ) {
        File f = new File( loc );
        if ( ! f.exists() ) {
            System.err.println( "File " + loc + " does not exist" );
            System.exit( 1 );
        }
        long leng = f.length();
        if ( leng == 0 ) {
            System.err.println( "File " + loc + " has zero length" );
            System.exit( 1 );
        }
        return leng;
    }

    public static String reportFileSize( String loc ) {
        long size = getFileSize( loc );
        long mb10 = Math.round( size * 10.0 / 1024 / 1024 );
        float mb = (float) ( mb10 / 10.0 );
        return Float.toString( mb ) + "M";
    }

}
