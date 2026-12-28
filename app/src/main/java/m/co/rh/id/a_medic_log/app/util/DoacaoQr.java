package m.co.rh.id.a_medic_log.app.util;

import android.graphics.Bitmap;
import android.graphics.Color;

import com.google.zxing.BarcodeFormat;
import com.google.zxing.MultiFormatWriter;
import com.google.zxing.common.BitMatrix;

/**
 * QR Code da campanha única de doação da Império Digital, gerado no
 * próprio aparelho (sem internet) com a biblioteca ZXing já usada no app.
 */
public final class DoacaoQr {
    public static final String URL_DOACAO =
            "https://www.doativa.com/ajude-a-manter-o-orcamento-rapido-gratis-para-autonomos";

    private DoacaoQr() {
    }

    public static Bitmap gerar(int tamanhoPx) {
        try {
            BitMatrix matrix = new MultiFormatWriter()
                    .encode(URL_DOACAO, BarcodeFormat.QR_CODE, tamanhoPx, tamanhoPx);
            Bitmap bitmap = Bitmap.createBitmap(tamanhoPx, tamanhoPx, Bitmap.Config.RGB_565);
            for (int x = 0; x < tamanhoPx; x++) {
                for (int y = 0; y < tamanhoPx; y++) {
                    bitmap.setPixel(x, y, matrix.get(x, y) ? Color.BLACK : Color.WHITE);
                }
            }
            return bitmap;
        } catch (Exception e) {
            return null;
        }
    }
}
