<?php

declare(strict_types=1);

namespace App\Tests\Unit;

use App\Entity\Fitment\Engine;
use App\Entity\Fitment\Fitment;
use App\Entity\Fitment\MachineVariant;
use App\Entity\Product\Product;
use App\Fitment\FitmentFinder;
use App\Fitment\FitResult;
use App\Fitment\PartPlace;
use PHPUnit\Framework\TestCase;

final class FitmentFinderTest extends TestCase
{
    private Engine $ursusEngine;
    private MachineVariant $c360;
    private MachineVariant $c3603p;

    protected function setUp(): void
    {
        $this->ursusEngine = new Engine('S-4003', 'Ursus', 4);
        $this->c360 = new MachineVariant('Ursus', 'C-360', 'C-360', 'ursus-c-360', $this->ursusEngine);
        $this->c3603p = new MachineVariant('Ursus', 'C-360', 'C-360-3P', 'ursus-c-360-3p', new Engine('AD3.152', 'Perkins', 3));
    }

    public function testNothingKnownGivesNoAnswer(): void
    {
        self::assertNull(FitmentFinder::evaluate([], $this->c360));
    }

    public function testEngineFitmentCoversOnlyMachinesWithThatEngine(): void
    {
        $fitments = [$this->fitment(null, $this->ursusEngine)];

        self::assertSame(FitResult::FITS, FitmentFinder::evaluate($fitments, $this->c360)?->state);
        self::assertSame(FitResult::UNCONFIRMED, FitmentFinder::evaluate($fitments, $this->c3603p)?->state);
    }

    public function testProposalIsNeverShownAsFitting(): void
    {
        self::assertSame(FitResult::UNCONFIRMED, FitmentFinder::evaluate([$this->fitment($this->c360, null, Fitment::STATUS_PROPOSED)], $this->c360)?->state);
    }

    public function testDecisionAboutMachineBeatsDecisionAboutEngine(): void
    {
        $rejected = $this->fitment($this->c360, null, Fitment::STATUS_REJECTED);
        $result = FitmentFinder::evaluate([$this->fitment(null, $this->ursusEngine), $rejected], $this->c360);

        self::assertSame(FitResult::NOT, $result?->state);
        self::assertSame($rejected, $result->fitment);
    }

    public function testYearLimit(): void
    {
        $fitment = $this->fitment($this->c360, null);
        $fitment->setYears(1976, 1982);

        self::assertSame(FitResult::YEAR_NEEDED, FitmentFinder::evaluate([$fitment], $this->c360)?->state);
        self::assertSame(FitResult::FITS, FitmentFinder::evaluate([$fitment], $this->c360, 1976)?->state);
        self::assertSame(FitResult::FITS, FitmentFinder::evaluate([$fitment], $this->c360, 1982)?->state);
        self::assertSame(FitResult::NOT, FitmentFinder::evaluate([$fitment], $this->c360, 1983)?->state);
    }

    public function testUniversalPartAndMachineTypedByHand(): void
    {
        self::assertSame(FitResult::UNIVERSAL, FitmentFinder::evaluate([$this->fitment(null, null)], $this->c360)?->state);
        self::assertSame(FitResult::UNCONFIRMED, FitmentFinder::evaluate([$this->fitment($this->c360, null)], null)?->state);
    }

    private function fitment(?MachineVariant $variant, ?Engine $engine, string $status = Fitment::STATUS_CONFIRMED): Fitment
    {
        $fitment = new Fitment(new Product(), $variant, $engine, PartPlace::WaterPump);
        $fitment->decide($status, 'Test');

        return $fitment;
    }
}
