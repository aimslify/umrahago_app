import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// Helper function to show AI Scan Visa Modal Bottom Sheet
void showAgentScanVisaModal(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (modalContext) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(modalContext).viewInsets.bottom,
        ),
        child: const SingleChildScrollView(
          child: AgentScanVisaView(),
        ),
      );
    },
  );
}

class AgentScanVisaView extends StatefulWidget {
  const AgentScanVisaView({super.key});

  @override
  State<AgentScanVisaView> createState() => _AgentScanVisaViewState();
}

class _AgentScanVisaViewState extends State<AgentScanVisaView> {
  bool _isScanning = false;
  bool _scannedSuccess = true;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.document_scanner_outlined,
                  color: AppColors.primary, size: 22),
              SizedBox(width: 8),
              Text(
                'AI Passport & Visa Scanner',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Simulated Viewfinder Scanner Frame
          Container(
            width: double.infinity,
            height: 180,
            decoration: BoxDecoration(
              color: const Color(0xFF071F17),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.royalGold, width: 2),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.crop_free_rounded,
                        color: AppColors.royalGold, size: 56),
                    SizedBox(height: 8),
                    Text(
                      'Align Pilgrim Passport Inside Frame',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),

                if (_isScanning)
                  const Positioned(
                    top: 20,
                    left: 20,
                    right: 20,
                    child: LinearProgressIndicator(
                      color: AppColors.royalGold,
                      backgroundColor: Colors.white12,
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  _isScanning = true;
                });
                Future.delayed(const Duration(milliseconds: 1500), () {
                  if (mounted) {
                    setState(() {
                      _isScanning = false;
                      _scannedSuccess = true;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        backgroundColor: Color(0xFF16A34A),
                        content: Text('Passport Extracted Successfully!'),
                      ),
                    );
                  }
                });
              },
              icon: const Icon(Icons.camera_alt_outlined, color: AppColors.primary),
              label: const Text(
                'Capture & Scan Passport',
                style: TextStyle(
                    color: AppColors.primary, fontWeight: FontWeight.bold),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),

          if (_scannedSuccess) ...[
            const SizedBox(height: 18),
            const Text(
              'Extracted Pilgrim Details',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),

            _buildScannedDetailRow('Pilgrim Name', 'Farhan Ahmed Qureshi'),
            _buildScannedDetailRow('Passport Number', 'Z8921043'),
            _buildScannedDetailRow('Date of Birth', '14 May 1988'),
            _buildScannedDetailRow('Passport Expiry', '12 Oct 2032'),
            _buildScannedDetailRow('Nationality', 'Indian'),

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      backgroundColor: AppColors.primary,
                      content:
                          Text('E-Visa Application Submitted for Processing!'),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Submit Pilgrim for E-Visa',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildScannedDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5)),
          Text(value,
              style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
