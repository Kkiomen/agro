<?php

declare(strict_types=1);

namespace App\B2B;

use Psr\Log\LoggerInterface;
use Symfony\Contracts\Cache\CacheInterface;
use Symfony\Contracts\Cache\ItemInterface;
use Symfony\Contracts\HttpClient\HttpClientInterface;

/**
 * Dane firmy po NIP z publicznego "Wykazu podatnikow VAT" Ministerstwa Finansow (wl-api.mf.gov.pl, bez klucza API).
 * Wyniki trzymamy w cache na dobe, zeby nie przekraczac limitow zapytan.
 */
final class CompanyLookup
{
    private const API = 'https://wl-api.mf.gov.pl/api/search/nip/%s?date=%s';

    public function __construct(
        private readonly HttpClientInterface $httpClient,
        private readonly CacheInterface $cache,
        private readonly LoggerInterface $logger,
    ) {
    }

    public static function normalizeNip(string $nip): string
    {
        return (string) preg_replace('/\D/', '', $nip);
    }

    /** Suma kontrolna NIP (wagi 6,5,7,2,3,4,5,6,7). */
    public static function isValidNip(string $nip): bool
    {
        $nip = self::normalizeNip($nip);
        if (1 !== preg_match('/^\d{10}$/', $nip)) {
            return false;
        }
        $weights = [6, 5, 7, 2, 3, 4, 5, 6, 7];
        $sum = 0;
        foreach ($weights as $i => $weight) {
            $sum += $weight * (int) $nip[$i];
        }

        return $sum % 11 === (int) $nip[9];
    }

    /** @return array{name: string, address: ?string, vatStatus: ?string}|null */
    public function find(string $nip): ?array
    {
        $nip = self::normalizeNip($nip);
        if (!self::isValidNip($nip)) {
            return null;
        }

        try {
            return $this->cache->get('agrosello_nip_' . $nip, function (ItemInterface $item) use ($nip): ?array {
                $item->expiresAfter(86400);
                $response = $this->httpClient->request('GET', sprintf(self::API, $nip, date('Y-m-d')), ['timeout' => 6]);
                if (200 !== $response->getStatusCode()) {
                    $item->expiresAfter(300);

                    return null;
                }
                $subject = $response->toArray(false)['result']['subject'] ?? null;
                if (!is_array($subject) || !isset($subject['name'])) {
                    return null;
                }

                return [
                    'name' => (string) $subject['name'],
                    'address' => $subject['workingAddress'] ?? $subject['residenceAddress'] ?? null,
                    'vatStatus' => $subject['statusVat'] ?? null,
                ];
            });
        } catch (\Throwable $e) {
            $this->logger->warning('Wyszukiwanie NIP nie powiodlo sie: ' . $e->getMessage());

            return null;
        }
    }
}
